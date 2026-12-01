import 'package:flutter/material.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Horizontal scrollable full-pill status filter bar with distinct per-status
/// active styling and smooth animated transitions.
class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onSelected,
    this.allLabel = 'Semua',
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.screenHorizontal,
      vertical: AppSpacing.xs,
    ),
  });

  final ReportStatus? selectedStatus;
  final ValueChanged<ReportStatus?> onSelected;
  final String allLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        children: [
          _StatusPill(
            label: allLabel,
            selected: selectedStatus == null,
            activeColor: Theme.of(context).colorScheme.primary,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: AppSpacing.xs),
          for (final status in ReportStatus.values) ...[
            _StatusPill(
              label: status.label,
              icon: status.icon,
              selected: selectedStatus == status,
              activeColor: AppColors.statusForeground(
                status,
                Theme.of(context).brightness,
              ),
              onTap: () => onSelected(status),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = selected
        ? (isDark
              ? activeColor.withValues(alpha: 0.24)
              : activeColor.withValues(alpha: 0.14))
        : colorScheme.surface;
    final borderColor = selected ? activeColor : theme.dividerColor;
    final foregroundColor = selected
        ? activeColor
        : colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: foregroundColor),
                const SizedBox(width: AppSpacing.xxs + 2),
              ],
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
