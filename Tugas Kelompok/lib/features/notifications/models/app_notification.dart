import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Audience of a notification document in `notifications/{notifId}`.
enum NotificationAudience {
  user('user'),
  admin('admin');

  const NotificationAudience(this.key);

  final String key;

  static NotificationAudience fromKey(String? raw) {
    for (final value in NotificationAudience.values) {
      if (value.key == raw) return value;
    }
    return NotificationAudience.user;
  }
}

/// Domain model representing a notification in `notifications/{notifId}`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.targetAudience,
    this.targetUserId,
    required this.reportId,
    required this.reportTitle,
    required this.title,
    required this.body,
    required this.status,
    required this.isRead,
    this.createdAt,
  });

  final String id;
  final NotificationAudience targetAudience;
  final String? targetUserId;
  final String reportId;
  final String reportTitle;
  final String title;
  final String body;
  final ReportStatus status;
  final bool isRead;
  final DateTime? createdAt;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      targetAudience: targetAudience,
      targetUserId: targetUserId,
      reportId: reportId,
      reportTitle: reportTitle,
      title: title,
      body: body,
      status: status,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

/// Payload for creating a new notification.
class NotificationDraft {
  const NotificationDraft({
    required this.targetAudience,
    this.targetUserId,
    required this.reportId,
    required this.reportTitle,
    required this.title,
    required this.body,
    required this.status,
  });

  final NotificationAudience targetAudience;
  final String? targetUserId;
  final String reportId;
  final String reportTitle;
  final String title;
  final String body;
  final ReportStatus status;
}
