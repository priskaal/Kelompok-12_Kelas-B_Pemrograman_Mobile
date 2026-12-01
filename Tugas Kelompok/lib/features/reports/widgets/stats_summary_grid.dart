import 'package:flutter/material.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Soft pill-shaped 2x2 summary grid with circular icon badges.
class StatsSummaryGrid extends StatelessWidget {
  const StatsSummaryGrid({
    super.key,
    required this.total,
    required this.submitted,
    required this.inProgress,
    required this.resolved,
  });

  final int total;
  final int submitted;
  final int inProgress;
  final int resolved;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatPill(
                  label: 'Total Laporan',
                  count: total,
                  accentColor: isDark ? AppColors.darkInfo : AppColors.navy,
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatPill(
                  label: 'Diterima',
                  count: submitted,
                  accentColor: AppColors.statusForeground(
                    ReportStatus.submitted,
                    brightness,
                  ),
                  icon: ReportStatus.submitted.icon,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatPill(
                  label: 'Diproses',
                  count: inProgress,
                  accentColor: AppColors.statusForeground(
                    ReportStatus.inProgress,
                    brightness,
                  ),
                  icon: ReportStatus.inProgress.icon,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatPill(
                  label: 'Selesai',
                  count: resolved,
                  accentColor: AppColors.statusForeground(
                    ReportStatus.resolved,
                    brightness,
                  ),
                  icon: ReportStatus.resolved.icon,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.count,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$count',
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
