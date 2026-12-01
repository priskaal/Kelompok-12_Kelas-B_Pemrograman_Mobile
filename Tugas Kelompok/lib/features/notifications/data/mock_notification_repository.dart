import 'dart:async';

import 'package:fixcampus/features/reports/models/facility_report.dart';

import '../models/app_notification.dart';
import 'notification_repository.dart';

/// In-memory mock implementation of [NotificationRepository].
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository() {
    _controller = StreamController<List<AppNotification>>.broadcast();
  }

  late final StreamController<List<AppNotification>> _controller;

  final List<AppNotification> _items = [
    AppNotification(
      id: 'notif-001',
      targetAudience: NotificationAudience.user,
      targetUserId: 'mock-student-1',
      reportId: 'rep-001',
      reportTitle: 'AC Ruang 201 Tidak Menyala',
      title: 'Status Laporan Diperbarui',
      body: 'Laporan "AC Ruang 201 Tidak Menyala" kini berstatus Diproses.',
      status: ReportStatus.inProgress,
      isRead: false,
      createdAt: DateTime(2026, 11, 27, 11, 0),
    ),
    AppNotification(
      id: 'notif-002',
      targetAudience: NotificationAudience.admin,
      reportId: 'rep-002',
      reportTitle: 'Proyektor Tidak Berfungsi',
      title: 'Laporan Baru Masuk',
      body: 'Proyektor Tidak Berfungsi (Gedung B, Ruang 103)',
      status: ReportStatus.submitted,
      isRead: false,
      createdAt: DateTime(2026, 11, 28, 8, 30),
    ),
  ];

  List<AppNotification> _filtered({
    required NotificationAudience audience,
    String? uid,
  }) {
    final result = _items.where((item) {
      if (item.targetAudience != audience) return false;
      if (audience == NotificationAudience.user) {
        return item.targetUserId == uid;
      }
      return true;
    }).toList();
    result.sort((a, b) {
      final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return result;
  }

  @override
  Stream<List<AppNotification>> watchUserNotifications(String uid) async* {
    yield _filtered(audience: NotificationAudience.user, uid: uid);
    await for (final _ in _controller.stream) {
      yield _filtered(audience: NotificationAudience.user, uid: uid);
    }
  }

  @override
  Stream<List<AppNotification>> watchAdminNotifications() async* {
    yield _filtered(audience: NotificationAudience.admin);
    await for (final _ in _controller.stream) {
      yield _filtered(audience: NotificationAudience.admin);
    }
  }

  @override
  Future<void> createNotification(NotificationDraft draft) async {
    _items.add(
      AppNotification(
        id: 'notif-${(_items.length + 1).toString().padLeft(3, '0')}',
        targetAudience: draft.targetAudience,
        targetUserId: draft.targetUserId,
        reportId: draft.reportId,
        reportTitle: draft.reportTitle,
        title: draft.title,
        body: draft.body,
        status: draft.status,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    _controller.add(_items);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final index = _items.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(isRead: true);
    _controller.add(_items);
  }

  @override
  Future<void> markAllAsRead(List<String> notificationIds) async {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      if (notificationIds.contains(_items[i].id) && !_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) _controller.add(_items);
  }

  void dispose() {
    _controller.close();
  }
}
