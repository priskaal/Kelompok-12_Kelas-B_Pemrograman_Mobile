import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/core/widgets/app_logo.dart';
import 'package:fixcampus/core/widgets/role_shell.dart';
import 'package:fixcampus/core/widgets/state_views.dart';
import 'package:fixcampus/features/auth/providers/auth_provider.dart';
import 'package:fixcampus/features/notifications/widgets/notification_bell_button.dart';
import 'package:fixcampus/features/profile/widgets/profile_avatar.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/report_card.dart';
import 'package:fixcampus/features/reports/widgets/stats_summary_grid.dart';

/// STU-01: Student Dashboard screen (Owner: Member 2).
class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final reports = context.watch<ReportProvider>();
    final firstName = user?.preferredName.split(' ').first ?? 'Mahasiswa';
    final recent = reports.allReports.take(3).toList();
    final textTheme = Theme.of(context).textTheme;

    return RoleShell(
      currentIndex: 0,
      onDestinationSelected: (index) {
        if (index == 1) context.go(AppRoutes.studentReports);
        if (index == 2) context.go(AppRoutes.studentProfile);
      },
      appBar: AppBar(
        title: const AppLogo(size: 34, compact: true),
        actions: [
          const NotificationBellButton(),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Tooltip(
              message: 'Profil Saya',
              child: ProfileAvatar(
                user: user,
                radius: 18,
                onTap: () => context.go(AppRoutes.studentProfile),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Buat Laporan',
        onPressed: () => context.push(AppRoutes.studentReportNew),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: reports.isLoading && reports.allReports.isEmpty
          ? const LoadingStateView(message: 'Memuat ringkasan laporan...')
          : reports.errorMessage != null && reports.allReports.isEmpty
          ? ErrorStateView(
              message: reports.errorMessage!,
              onRetry: reports.retryLoad,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                88,
              ),
              children: [
                Text('Halo, $firstName!', style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.md),
                StatsSummaryGrid(
                  total: reports.totalCount,
                  submitted: reports.submittedCount,
                  inProgress: reports.inProgressCount,
                  resolved: reports.resolvedCount,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Laporan Terbaru',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.studentReports),
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (recent.isEmpty)
                  EmptyStateView(
                    icon: Icons.assignment_outlined,
                    title: 'Belum ada laporan',
                    message: 'Laporan yang Anda kirim akan muncul di sini beserta status penanganannya.',
                    actionLabel: 'Buat Laporan',
                    onAction: () => context.push(AppRoutes.studentReportNew),
                  )
                else
                  for (final report in recent) ...[
                    ReportCard(
                      report: report,
                      onTap: () => context.push(
                        AppRoutes.studentReportDetail(report.id),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
    );
  }
}
