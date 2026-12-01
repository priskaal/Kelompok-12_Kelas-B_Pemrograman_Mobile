import '../models/app_notification.dart';

/// Contract for notification streams, creation, and read tracking.
abstract class NotificationRepository {
  Stream<List<AppNotification>> watchUserNotifications(String uid);

  Stream<List<AppNotification>> watchAdminNotifications();

  Future<void> createNotification(NotificationDraft draft);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead(List<String> notificationIds);
}
