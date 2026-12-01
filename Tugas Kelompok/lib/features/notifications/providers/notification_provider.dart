import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

import '../data/notification_repository.dart';
import '../models/app_notification.dart';
import '../services/local_notification_service.dart';

/// Session-scoped notification stream & unread counter.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({
    required NotificationRepository repository,
    LocalNotificationService? localService,
  }) : _repository = repository,
       _localService = localService ?? LocalNotificationService();

  final NotificationRepository _repository;
  final LocalNotificationService _localService;
  StreamSubscription<List<AppNotification>>? _subscription;

  String? _activeUid;
  UserRole? _activeRole;
  int _sessionGeneration = 0;
  bool _initialBatchLoaded = false;
  final Set<String> _knownIds = {};

  List<AppNotification> _notifications = const [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void syncSession(AppUser? user) {
    if (user == null) {
      _clearSession();
      return;
    }
    if (_activeUid == user.uid && _activeRole == user.role) {
      return;
    }
    _activeUid = user.uid;
    _activeRole = user.role;
    _subscribe(user.uid, user.role);
  }

  void retryLoad() {
    if (_activeUid == null || _activeRole == null) return;
    _subscribe(_activeUid!, _activeRole!);
  }

  void _subscribe(String uid, UserRole role) {
    _subscription?.cancel();
    final generation = ++_sessionGeneration;
    _initialBatchLoaded = false;
    _knownIds.clear();
    _notifications = const [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final stream = role == UserRole.admin
        ? _repository.watchAdminNotifications()
        : _repository.watchUserNotifications(uid);

    _subscription = stream.listen(
      (items) {
        if (_disposed || generation != _sessionGeneration) return;

        if (_initialBatchLoaded) {
          for (final item in items) {
            if (!item.isRead && !_knownIds.contains(item.id)) {
              _localService.show(
                id: item.id.hashCode & 0x7fffffff,
                title: item.title,
                body: item.body,
                payload: item.reportId,
              );
            }
          }
        }
        _knownIds
          ..clear()
          ..addAll(items.map((e) => e.id));
        _initialBatchLoaded = true;

        _notifications = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        if (_disposed || generation != _sessionGeneration) return;
        _isLoading = false;
        _errorMessage = 'Gagal memuat notifikasi.';
        notifyListeners();
      },
    );
  }

  void _clearSession() {
    if (_activeUid == null && _notifications.isEmpty && !_isLoading) return;
    _sessionGeneration++;
    _subscription?.cancel();
    _subscription = null;
    _activeUid = null;
    _activeRole = null;
    _initialBatchLoaded = false;
    _knownIds.clear();
    _notifications = const [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> notifyNewReport({
    required String reportId,
    required String title,
    required String location,
  }) async {
    try {
      await _repository.createNotification(
        NotificationDraft(
          targetAudience: NotificationAudience.admin,
          reportId: reportId,
          reportTitle: title.trim(),
          title: 'Laporan Baru Masuk',
          body: '${title.trim()} (${location.trim()})',
          status: ReportStatus.submitted,
        ),
      );
    } catch (_) {
      // Do not fail report submission if notification write fails.
    }
  }

  Future<void> notifyStatusUpdated({
    required FacilityReport report,
    required ReportStatus newStatus,
  }) async {
    try {
      await _repository.createNotification(
        NotificationDraft(
          targetAudience: NotificationAudience.user,
          targetUserId: report.userId,
          reportId: report.id,
          reportTitle: report.title,
          title: 'Status Laporan Diperbarui',
          body: 'Laporan "${report.title}" kini berstatus ${newStatus.label}.',
          status: newStatus,
        ),
      );
    } catch (_) {
      // Do not fail status update if notification write fails.
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final unreadIds = _notifications
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList();
    if (unreadIds.isEmpty) return;
    try {
      await _repository.markAllAsRead(unreadIds);
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
