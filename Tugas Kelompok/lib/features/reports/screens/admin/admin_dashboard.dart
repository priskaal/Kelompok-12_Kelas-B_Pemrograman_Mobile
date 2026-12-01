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
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/report_card.dart';
import 'package:fixcampus/features/reports/widgets/stats_summary_grid.dart';

/// ADM-01: Admin Dashboard screen (Owner: Member 3).
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final reports = context.watch<ReportProvider>();
    final recent = reports.allReports.take(5).toList();
    final textTheme = Theme.of(context).textTheme;

    return RoleShell(
      currentIndex: 0,
      onDestinationSelected: (index) {
        if (index == 1) context.go(AppRoutes.adminReports);
        if (index == 2) context.go(AppRoutes.adminProfile);
      },
      appBar: AppBar(
        title: const Row(
          children: [
            AppLogo(size: 32, showWordmark: false),
            SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text('Dashboard Admin', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.xs),
            child: NotificationBellButton(),
          ),
        ],
      ),
      body: reports.isLoading && reports.allReports.isEmpty
          ? const LoadingStateView(message: 'Memuat antrean laporan...')
          : reports.errorMessage != null && reports.allReports.isEmpty
          ? ErrorStateView(
              message: reports.errorMessage!,
              onRetry: reports.retryLoad,
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                Text(
                  'Halo, ${user?.name ?? 'Admin'}',
                  style: textTheme.headlineMedium,
                ),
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
                      onPressed: () => context.go(AppRoutes.adminReports),
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (recent.isEmpty)
                  const EmptyStateView(
                    icon: Icons.inbox_outlined,
                    title: 'Belum ada laporan',
                    message:
                        'Laporan mahasiswa yang masuk akan tampil di sini.',
                  )
                else
                  for (final report in recent) ...[
                    ReportCard(
                      report: report,
                      showReporter: true,
                      onTap: () =>
                          context.push(AppRoutes.adminReportDetail(report.id)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
    );
  }
}
