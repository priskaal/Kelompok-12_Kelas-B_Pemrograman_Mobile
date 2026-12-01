import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Displays local Android status-bar notifications when new updates arrive.
/// Safely degrades to a no-op in widget tests or unsupported desktop hosts.
class LocalNotificationService {
  LocalNotificationService({bool enabled = true}) : _enabled = enabled;

  final bool _enabled;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (!_enabled || _initialized || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidSettings),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Ignore plugin errors in headless or unsupported test environments.
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_enabled || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      if (!_initialized) {
        await initialize();
      }
      const androidDetails = AndroidNotificationDetails(
        'sipajamma_updates',
        'Pembaruan Laporan SiPajamma',
        channelDescription:
            'Notifikasi laporan baru dan pembaruan status fasilitas kampus.',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: androidDetails),
        payload: payload,
      );
    } catch (_) {
      // Never crash app flow if local notification plugin is unavailable.
    }
  }
}
