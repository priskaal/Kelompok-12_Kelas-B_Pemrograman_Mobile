import 'package:flutter/material.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Semantic status badge combining icon, text, and theme-aware high-contrast colors.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final fg = AppColors.statusForeground(status, brightness);
    final bg = AppColors.statusBackground(status, brightness);

    return Semantics(
      label: 'Status: ${status.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xxs + 2),
            Text(
              status.label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
