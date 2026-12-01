import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

import '../models/app_notification.dart';
import 'notification_repository.dart';

/// Cloud Firestore implementation of [NotificationRepository].
class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  @override
  Stream<List<AppNotification>> watchUserNotifications(String uid) {
    return _notifications
        .where('targetAudience', isEqualTo: NotificationAudience.user.key)
        .where('targetUserId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<AppNotification>> watchAdminNotifications() {
    return _notifications
        .where('targetAudience', isEqualTo: NotificationAudience.admin.key)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> createNotification(NotificationDraft draft) async {
    await _notifications.add({
      'targetAudience': draft.targetAudience.key,
      'targetUserId': draft.targetUserId,
      'reportId': draft.reportId,
      'reportTitle': draft.reportTitle,
      'title': draft.title,
      'body': draft.body,
      'statusKey': draft.status.key,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  @override
  Future<void> markAllAsRead(List<String> notificationIds) async {
    if (notificationIds.isEmpty) return;
    final batch = _firestore.batch();
    for (final id in notificationIds) {
      batch.update(_notifications.doc(id), {'isRead': true});
    }
    await batch.commit();
  }

  AppNotification _fromFirestore(String id, Map<String, dynamic> data) {
    final createdAtRaw = data['createdAt'];
    return AppNotification(
      id: id,
      targetAudience: NotificationAudience.fromKey(
        data['targetAudience'] as String?,
      ),
      targetUserId: data['targetUserId'] as String?,
      reportId: (data['reportId'] as String?) ?? '',
      reportTitle: (data['reportTitle'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      status: ReportStatus.fromKey(
        (data['statusKey'] as String?) ?? ReportStatus.submitted.key,
      ),
      isRead: (data['isRead'] as bool?) ?? false,
      createdAt: createdAtRaw is Timestamp ? createdAtRaw.toDate() : null,
    );
  }
}
