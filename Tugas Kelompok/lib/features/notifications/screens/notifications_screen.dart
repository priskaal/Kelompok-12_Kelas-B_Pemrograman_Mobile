import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/core/utils/date_formatter.dart';
import 'package:fixcampus/core/widgets/state_views.dart';
import 'package:fixcampus/features/auth/providers/auth_provider.dart';
import 'package:fixcampus/features/notifications/providers/notification_provider.dart';
import 'package:fixcampus/features/reports/widgets/status_chip.dart';

/// In-app notification center for both Student and Admin.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final isAdmin = context.watch<AuthProvider>().user?.isAdmin ?? false;
    final items = provider.notifications;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (provider.unreadCount > 0)
            TextButton(
              onPressed: provider.markAllAsRead,
              child: const Text('Tandai dibaca'),
            ),
        ],
      ),
      body: SafeArea(
        child: provider.isLoading && items.isEmpty
            ? const LoadingStateView(message: 'Memuat notifikasi...')
            : provider.errorMessage != null && items.isEmpty
            ? ErrorStateView(
                message: provider.errorMessage!,
                onRetry: provider.retryLoad,
              )
            : items.isEmpty
            ? const EmptyStateView(
                icon: Icons.notifications_none_rounded,
                title: 'Belum ada notifikasi',
                message: 'Pembaruan status laporan dan informasi baru akan muncul di sini.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    color: item.isRead
                        ? null
                        : colorScheme.primaryContainer.withValues(alpha: 0.25),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        if (!item.isRead) {
                          provider.markAsRead(item.id);
                        }
                        if (item.reportId.isNotEmpty) {
                          context.push(
                            isAdmin
                                ? AppRoutes.adminReportDetail(item.reportId)
                                : AppRoutes.studentReportDetail(item.reportId),
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (!item.isRead) ...[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(
                                      right: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: textTheme.labelLarge?.copyWith(
                                      fontWeight: item.isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(status: item.status),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(item.body, style: textTheme.bodyMedium),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              DateFormatter.format(item.createdAt),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
