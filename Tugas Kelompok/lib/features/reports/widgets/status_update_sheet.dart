import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/notifications/providers/notification_provider.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';

/// Testing hooks for [showStatusUpdateSheet].
class StatusUpdateSheetHooks {
  StatusUpdateSheetHooks._();

  @visibleForTesting
  static Future<String?> Function()? debugProofPicker;
}

/// Shows modal bottom sheet allowing admin to update [report] status (§3.4 ADM-03),
/// requiring completion proof photo upload when transitioning to "Selesai".
/// Returns `true` if status was updated.
Future<bool> showStatusUpdateSheet(
  BuildContext context, {
  required FacilityReport report,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheet),
      ),
    ),
    builder: (sheetContext) => _StatusUpdateSheetContent(report: report),
  );
  return result ?? false;
}

class _StatusUpdateSheetContent extends StatefulWidget {
  const _StatusUpdateSheetContent({required this.report});

  final FacilityReport report;

  @override
  State<_StatusUpdateSheetContent> createState() =>
      _StatusUpdateSheetContentState();
}

class _StatusUpdateSheetContentState extends State<_StatusUpdateSheetContent> {
  static const int _maxOriginalBytes = 5 * 1024 * 1024;
  static const int _maxEncodedLength = 350000;
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final _picker = ImagePicker();
  late ReportStatus _selected;
  String? _proofBase64;
  Uint8List? _proofBytes;
  bool _isPickingProof = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _selected = widget.report.status;
    final existing = widget.report.resolutionPhotoBase64;
    if (existing != null && existing.isNotEmpty) {
      try {
        _proofBytes = base64Decode(existing);
        _proofBase64 = existing;
      } catch (_) {
        // Ignore corrupted legacy proof image.
      }
    }
  }

  Future<void> _pickProofPhoto() async {
    if (_isPickingProof) return;

    if (StatusUpdateSheetHooks.debugProofPicker != null) {
      setState(() => _isPickingProof = true);
      try {
        final encoded = await StatusUpdateSheetHooks.debugProofPicker!();
        if (!mounted || encoded == null) return;
        final bytes = base64Decode(encoded);
        if (bytes.lengthInBytes > _maxOriginalBytes ||
            encoded.length > _maxEncodedLength) {
          setState(() {
            _localError = 'Ukuran foto bukti maksimal 5 MB.';
          });
          return;
        }
        setState(() {
          _proofBase64 = encoded;
          _proofBytes = bytes;
          _localError = null;
        });
      } finally {
        if (mounted) setState(() => _isPickingProof = false);
      }
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Foto Bukti'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() {
      _isPickingProof = true;
      _localError = null;
    });
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 45,
      );
      if (picked == null || !mounted) return;

      final ext = picked.name.split('.').last.toLowerCase();
      if (picked.name.contains('.') && !_allowedExtensions.contains(ext)) {
        setState(() {
          _localError = 'Format foto harus JPG, PNG, atau WebP.';
        });
        return;
      }

      final fileSize = await picked.length();
      if (fileSize > _maxOriginalBytes) {
        if (!mounted) return;
        setState(() {
          _localError = 'Ukuran file foto maksimal 5 MB.';
        });
        return;
      }

      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);
      if (encoded.length > _maxEncodedLength) {
        if (!mounted) return;
        setState(() {
          _localError = 'Ukuran hasil kompresi foto masih terlalu besar. Pilih foto lain.';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _proofBase64 = encoded;
        _proofBytes = bytes;
        _localError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _localError = 'Gagal mengambil foto bukti. Periksa izin aplikasi.';
      });
    } finally {
      if (mounted) setState(() => _isPickingProof = false);
    }
  }

  Future<void> _save() async {
    final hasNewProof =
        _proofBase64 != null &&
        _proofBase64 != widget.report.resolutionPhotoBase64;
    if (_selected == widget.report.status && !hasNewProof) return;

    if (_selected == ReportStatus.resolved &&
        (_proofBase64 == null || _proofBase64!.isEmpty)) {
      setState(() {
        _localError = 'Foto bukti penyelesaian wajib diunggah sebelum status diubah ke Selesai.';
      });
      return;
    }

    // Confirm stage regression (e.g. Selesai -> Diproses) per §2.1 & §3.4 ADM-03.
    if (_selected.stepIndex < widget.report.status.stepIndex) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kembalikan tahap status?'),
          content: Text(
            'Status akan diubah mundur dari "${widget.report.status.label}" ke "${_selected.label}". Lanjutkan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Lanjutkan'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _localError = null);
    final provider = context.read<ReportProvider>();
    final ok = await provider.updateStatus(
      widget.report.id,
      _selected,
      resolutionPhotoBase64: _proofBase64,
    );
    if (!mounted) return;
    if (ok) {
      await context.read<NotificationProvider>().notifyStatusUpdated(
        report: widget.report,
        newStatus: _selected,
      );
      if (mounted) Navigator.of(context).pop(true);
    } else {
      setState(
        () => _localError =
            provider.errorMessage ?? 'Gagal memperbarui status laporan.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<ReportProvider>().isSubmitting;
    final hasChanged =
        _selected != widget.report.status ||
        (_proofBase64 != null &&
            _proofBase64 != widget.report.resolutionPhotoBase64);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final showProofSection = _selected == ReportStatus.resolved;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Perbarui Status Laporan', style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Pilih status penanganan terbaru untuk laporan ini.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RadioGroup<ReportStatus>(
            groupValue: _selected,
            onChanged: (value) {
              if (isSubmitting || value == null) return;
              setState(() {
                _selected = value;
                _localError = null;
              });
            },
            child: Column(
              children: [
                for (final option in ReportStatus.values)
                  RadioListTile<ReportStatus>(
                    value: option,
                    contentPadding: EdgeInsets.zero,
                    title: Text(option.label),
                    secondary: Icon(
                      option.icon,
                      color: AppColors.statusForeground(
                        option,
                        theme.brightness,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (showProofSection) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Foto Bukti Penyelesaian *', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Wajib diunggah saat status Selesai (JPG/PNG/WebP, maks 5 MB).',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_proofBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                child: Image.memory(
                  _proofBytes!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: (isSubmitting || _isPickingProof)
                          ? null
                          : _pickProofPhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Ganti Foto'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: (isSubmitting || _isPickingProof)
                        ? null
                        : () => setState(() {
                            _proofBase64 = null;
                            _proofBytes = null;
                          }),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Hapus'),
                  ),
                ],
              ),
            ] else
              OutlinedButton.icon(
                onPressed: (isSubmitting || _isPickingProof)
                    ? null
                    : _pickProofPhoto,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(
                  _isPickingProof
                      ? 'Memproses foto...'
                      : 'Unggah Bukti Perbaikan',
                ),
              ),
          ],
          if (_localError != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _localError!,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: (!hasChanged || isSubmitting || _isPickingProof)
                      ? null
                      : _save,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
