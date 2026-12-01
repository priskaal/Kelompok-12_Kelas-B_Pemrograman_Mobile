import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/core/utils/validators.dart';
import 'package:fixcampus/features/notifications/providers/notification_provider.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/location_picker_section.dart';

/// STU-02: Create Report screen with mandatory photo attachment (Owner: Member 2).
class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  /// Test hook to simulate picking a compressed base64 photo without native channels.
  @visibleForTesting
  static Future<String?> Function()? debugPhotoPicker;

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  ReportCategory? _selectedCategory;
  String? _photoBase64;
  Uint8List? _photoBytes;
  String? _photoError;
  double? _latitude;
  double? _longitude;
  String? _address;
  bool _isAnonymous = false;
  bool _isPickingPhoto = false;
  bool _submittedSuccessfully = false;

  bool get _hasDraft =>
      _titleController.text.trim().isNotEmpty ||
      _locationController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty ||
      _selectedCategory != null ||
      _photoBase64 != null ||
      _latitude != null ||
      _isAnonymous;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;

    if (CreateReportScreen.debugPhotoPicker != null) {
      setState(() => _isPickingPhoto = true);
      try {
        final encoded = await CreateReportScreen.debugPhotoPicker!();
        if (!mounted || encoded == null) return;
        final bytes = base64Decode(encoded);
        setState(() {
          _photoBase64 = encoded;
          _photoBytes = bytes;
          _photoError = null;
        });
      } finally {
        if (mounted) setState(() => _isPickingPhoto = false);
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
                title: const Text('Ambil dari Kamera'),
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

    setState(() => _isPickingPhoto = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 45,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);
      if (encoded.length > 400000) {
        if (!mounted) return;
        setState(() {
          _photoError =
              'Ukuran foto terlalu besar. Pilih foto yang lebih kecil.';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _photoBase64 = encoded;
        _photoBytes = bytes;
        _photoError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _photoError =
            'Gagal mengambil foto. Pastikan izin kamera/galeri aktif.';
      });
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<bool> _confirmDiscard() async {
    if (_submittedSuccessfully || !_hasDraft) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buang draf laporan?'),
        content: const Text(
          'Isi laporan yang belum dikirim akan hilang jika Anda keluar dari halaman ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Mengisi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    final hasPhoto = _photoBase64 != null && _photoBase64!.isNotEmpty;
    if (!hasPhoto) {
      setState(() => _photoError = 'Foto kerusakan wajib dilampirkan.');
    }
    if (!formValid || !hasPhoto) return;

    final category = _selectedCategory;
    if (category == null) return;

    final provider = context.read<ReportProvider>();
    final createdId = await provider.createReport(
      ReportDraft(
        title: _titleController.text,
        category: category,
        location: _locationController.text,
        description: _descriptionController.text,
        photoBase64: _photoBase64,
        isAnonymous: _isAnonymous,
        latitude: _latitude,
        longitude: _longitude,
        address: _address,
      ),
    );

    if (!mounted) return;
    if (createdId != null) {
      setState(() => _submittedSuccessfully = true);
      await context.read<NotificationProvider>().notifyNewReport(
        reportId: createdId,
        title: _titleController.text,
        location: _locationController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dikirim.')),
      );
      context.go(AppRoutes.studentReports);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: _submittedSuccessfully || !_hasDraft,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscard();
        if (shouldPop && mounted) {
          setState(() => _submittedSuccessfully = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).pop();
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Buat Laporan')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Lengkapi informasi dan foto kerusakan fasilitas agar tim kampus dapat segera menindaklanjuti.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 100,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Judul Laporan *',
                      hintText: 'Contoh: AC Ruang 201 tidak menyala',
                    ),
                    validator: Validators.reportTitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<ReportCategory>(
                    initialValue: _selectedCategory,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Fasilitas *',
                    ),
                    hint: const Text('Pilih kategori kerusakan'),
                    items: [
                      for (final category in ReportCategory.values)
                        DropdownMenuItem<ReportCategory>(
                          value: category,
                          child: Row(
                            children: [
                              Icon(
                                category.icon,
                                size: 18,
                                color: AppColors.navy,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(category.label),
                            ],
                          ),
                        ),
                    ],
                    onChanged: provider.isSubmitting
                        ? null
                        : (value) => setState(() => _selectedCategory = value),
                    validator: (value) =>
                        value == null ? 'Kategori wajib dipilih.' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LocationPickerSection(
                    locationController: _locationController,
                    latitude: _latitude,
                    longitude: _longitude,
                    address: _address,
                    enabled: !provider.isSubmitting,
                    onLocationChanged: (result) {
                      setState(() {
                        _latitude = result?.latitude;
                        _longitude = result?.longitude;
                        _address = result?.address;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _descriptionController,
                    maxLength: 1000,
                    minLines: 4,
                    maxLines: 6,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Kerusakan *',
                      hintText: 'Jelaskan kondisi fasilitas yang rusak...',
                      alignLabelWithHint: true,
                    ),
                    validator: Validators.reportDescription,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Foto Kerusakan *', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  if (_photoBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                      child: Image.memory(
                        _photoBytes!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                (provider.isSubmitting || _isPickingPhoto)
                                ? null
                                : _pickPhoto,
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('Ganti Foto'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: (provider.isSubmitting || _isPickingPhoto)
                              ? null
                              : () => setState(() {
                                  _photoBase64 = null;
                                  _photoBytes = null;
                                }),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ] else
                    OutlinedButton.icon(
                      onPressed: (provider.isSubmitting || _isPickingPhoto)
                          ? null
                          : _pickPhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        _isPickingPhoto
                            ? 'Memproses foto...'
                            : 'Tambah Foto Kerusakan',
                      ),
                    ),
                  if (_photoError != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _photoError!,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.errorText,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: SwitchListTile(
                      value: _isAnonymous,
                      onChanged: provider.isSubmitting
                          ? null
                          : (value) => setState(() => _isAnonymous = value),
                      title: const Text('Kirim sebagai anonim'),
                      subtitle: const Text(
                        'Nama Anda tidak ditampilkan kepada pengguna lain (muncul sebagai "Anonim"). Identitas asli tetap tersimpan di sistem dan hanya terlihat oleh admin untuk akuntabilitas.',
                      ),
                    ),
                  ),
                  if (provider.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSmall,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppColors.errorText,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              provider.errorMessage!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.errorText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: provider.isSubmitting ? null : _submit,
                    child: provider.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Kirim Laporan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
