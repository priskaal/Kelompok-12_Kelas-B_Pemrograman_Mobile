import 'package:flutter/material.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Three-stage progress indicator illustrating the current report stage.
class ReportProgressStepper extends StatelessWidget {
  const ReportProgressStepper({super.key, required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final currentStep = status.stepIndex;
    const stages = [
      (
        status: ReportStatus.submitted,
        subtitle: 'Laporan tercatat dan menunggu pemeriksaan admin.',
      ),
      (
        status: ReportStatus.inProgress,
        subtitle: 'Tim fasilitas sedang menindaklanjuti kerusakan.',
      ),
      (
        status: ReportStatus.resolved,
        subtitle: 'Penanganan fasilitas telah dinyatakan selesai.',
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progres Penanganan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < stages.length; i++) ...[
              _StepRow(
                title: stages[i].status.label,
                subtitle: stages[i].subtitle,
                isCompleted: i < currentStep,
                isCurrent: i == currentStep,
                isLast: i == stages.length - 1,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLast,
  });

  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor = isDark ? AppColors.darkSuccess : AppColors.success;

    final active = isCompleted || isCurrent;
    final circleColor = isCurrent
        ? colorScheme.primary
        : isCompleted
        ? successColor
        : colorScheme.outline;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: active ? circleColor : colorScheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: circleColor, width: 2),
                ),
                child: active
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isCompleted ? successColor : colorScheme.outline,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                      color: active
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
