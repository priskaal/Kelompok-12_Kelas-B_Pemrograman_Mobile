import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/utils/date_formatter.dart';
import 'package:fixcampus/core/widgets/state_views.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/report_map_preview.dart';
import 'package:fixcampus/features/reports/widgets/report_progress_stepper.dart';
import 'package:fixcampus/features/reports/widgets/status_chip.dart';

/// STU-04 (and shared body for ADM-03): Report Detail screen (Owner: Member 3).
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.reportId,
    this.showReporter = false,
    this.bottomAction,
  });

  final String reportId;
  final bool showReporter;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final report = provider.findById(reportId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      bottomNavigationBar: report != null && bottomAction != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                child: bottomAction,
              ),
            )
          : null,
      body: SafeArea(
        child: provider.isLoading && report == null
            ? const LoadingStateView(message: 'Memuat detail laporan...')
            : report == null
            ? const EmptyStateView(
                icon: Icons.assignment_late_outlined,
                title: 'Laporan tidak ditemukan',
                message: 'Laporan tidak tersedia, telah dihapus, atau Anda tidak memiliki akses.',
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusChip(status: report.status),
                          const SizedBox(height: AppSpacing.sm),
                          Text(report.title, style: textTheme.headlineSmall),
                          const SizedBox(height: AppSpacing.md),
                          _MetadataRow(
                            icon: report.category.icon,
                            label: 'Kategori',
                            value: report.category.label,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _MetadataRow(
                            icon: Icons.location_on_outlined,
                            label: 'Lokasi',
                            value: report.location,
                          ),
                          if (report.address != null &&
                              report.address!.trim().isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _MetadataRow(
                              icon: Icons.place_outlined,
                              label: 'Alamat',
                              value: report.address!,
                            ),
                          ],
                          if (showReporter) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _MetadataRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Pelapor',
                              value: report.isAnonymous
                                  ? '${report.reporterName ?? 'ID: ${report.userId}'} (Dikirim anonim)'
                                  : (report.reporterName ??
                                        'ID: ${report.userId}'),
                            ),
                          ] else if (report.isAnonymous) ...[
                            const SizedBox(height: AppSpacing.xs),
                            const _MetadataRow(
                              icon: Icons.visibility_off_outlined,
                              label: 'Pelapor',
                              value: 'Anonim',
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xs),
                          _MetadataRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Dikirim',
                            value: DateFormatter.format(report.createdAt),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _MetadataRow(
                            icon: Icons.update_rounded,
                            label: 'Diperbarui',
                            value: DateFormatter.format(report.updatedAt),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (report.hasCoordinates) ...[
                    ReportMapPreview(
                      latitude: report.latitude!,
                      longitude: report.longitude!,
                      googleMapsUrl: report.googleMapsUrl!,
                      address: report.address,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deskripsi Kerusakan',
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(report.description, style: textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_tryDecodePhoto(report.photoBase64)
                      case final bytes?) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Foto Kerusakan', style: textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusControl,
                              ),
                              child: Image.memory(
                                bytes,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (_tryDecodePhoto(report.resolutionPhotoBase64)
                      case final proofBytes?) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_outlined,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  'Bukti Penyelesaian',
                                  style: textTheme.titleLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusControl,
                              ),
                              child: Image.memory(
                                proofBytes,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  ReportProgressStepper(status: report.status),
                ],
              ),
      ),
    );
  }

  Uint8List? _tryDecodePhoto(String? encoded) {
    if (encoded == null || encoded.isEmpty) return null;
    try {
      return base64Decode(encoded);
    } catch (_) {
      return null;
    }
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
