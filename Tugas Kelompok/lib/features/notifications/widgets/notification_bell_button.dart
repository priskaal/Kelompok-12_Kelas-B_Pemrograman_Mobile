import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/features/auth/providers/auth_provider.dart';
import 'package:fixcampus/features/notifications/providers/notification_provider.dart';

/// AppBar bell action showing live unread notification count.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final isAdmin = context.watch<AuthProvider>().user?.isAdmin ?? false;

    return IconButton(
      tooltip: 'Notifikasi',
      onPressed: () => context.push(
        isAdmin ? AppRoutes.adminNotifications : AppRoutes.studentNotifications,
      ),
      icon: Badge.count(
        count: unreadCount,
        isLabelVisible: unreadCount > 0,
        child: Icon(
          unreadCount > 0
              ? Icons.notifications_active_outlined
              : Icons.notifications_outlined,
        ),
      ),
    );
  }
}
