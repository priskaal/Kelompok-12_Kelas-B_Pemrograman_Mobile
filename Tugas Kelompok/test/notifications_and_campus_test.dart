import 'dart:convert';

import 'package:fixcampus/app.dart';
import 'package:fixcampus/features/auth/data/mock_auth_repository.dart';
import 'package:fixcampus/features/notifications/data/mock_notification_repository.dart';
import 'package:fixcampus/features/notifications/services/local_notification_service.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:fixcampus/features/reports/screens/student/create_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _samplePhotoBase64 = base64Encode(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

class _SpyLocalNotificationService extends LocalNotificationService {
  _SpyLocalNotificationService() : super(enabled: true);

  final List<({String title, String body})> shown = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add((title: title, body: body));
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Student views public Laporan Kampus without reporter privacy leak and receives notifications',
    (tester) async {
      final authRepo = MockAuthRepository();
      String? currentUid;
      authRepo.watchSession().listen((u) => currentUid = u?.uid);
      final reportRepo = MockReportRepository(
        currentUserIdProvider: () => currentUid,
      );
      final notifRepo = MockNotificationRepository();
      final spyLocal = _SpyLocalNotificationService();
      addTearDown(() {
        authRepo.dispose();
        reportRepo.dispose();
        notifRepo.dispose();
      });

      await tester.pumpWidget(
        FixCampusApp(
          authRepository: authRepo,
          reportRepository: reportRepo,
          notificationRepository: notifRepo,
          localNotificationService: spyLocal,
          isMockMode: true,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Student Andi signs in.
      await tester.ensureVisible(find.text('Mahasiswa (Andi)'));
      await tester.tap(find.text('Mahasiswa (Andi)'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Unread badge '1' is visible on NotificationBellButton.
      expect(find.text('1'), findsAtLeastNWidgets(1));

      // 2. Open Laporan -> switch to Laporan Kampus tab -> sees Siti's reports
      // without exposing Siti Rahma's identity.
      await tester.tap(find.text('Laporan'));
      await tester.pumpAndSettle();
      expect(find.text('Kursi Kelas Rusak'), findsNothing);

      await tester.tap(find.text('Laporan Kampus'));
      await tester.pumpAndSettle();
      expect(find.text('Kursi Kelas Rusak'), findsOneWidget);
      expect(find.textContaining('Siti Rahma'), findsNothing);

      // Search inside Laporan Kampus.
      await tester.enterText(find.byType(TextField), 'Keran');
      await tester.pumpAndSettle();
      expect(find.text('Keran Toilet Bocor'), findsOneWidget);
      expect(find.text('Kursi Kelas Rusak'), findsNothing);

      // 3. Student creates a new report -> Admin gets notification.
      CreateReportScreen.debugPhotoPicker = () async => _samplePhotoBase64;
      addTearDown(() => CreateReportScreen.debugPhotoPicker = null);

      await tester.tap(find.byTooltip('Buat Laporan'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Laporan *'),
        'Meja Dosen Patah',
      );
      await tester.tap(find.text('Pilih kategori kerusakan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Furnitur').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi *'),
        'Gedung A, Ruang 102',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Kerusakan *'),
        'Kaki meja dosen di depan kelas patah satu.',
      );
      await tester.ensureVisible(find.text('Tambah Foto Kerusakan'));
      await tester.tap(find.text('Tambah Foto Kerusakan'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Kirim Laporan'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Log out Student Andi.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Keluar'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // 4. Admin logs in, opens Notifikasi, sees 'Laporan Baru Masuk', opens report,
      // updates status to Diproses -> student receives notification.
      await tester.ensureVisible(find.text('Admin Fasilitas'));
      await tester.tap(find.text('Admin Fasilitas'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Laporan Baru Masuk'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Meja Dosen Patah'), findsAtLeastNWidgets(1));

      await tester.tap(find.textContaining('Meja Dosen Patah').first);
      await tester.pumpAndSettle();
      expect(find.text('Detail Laporan'), findsOneWidget);

      await tester.tap(find.text('Perbarui Status'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diproses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Log out Admin, log back in as Andi to verify status notification.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Keluar'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('Mahasiswa (Andi)'));
      await tester.tap(find.text('Mahasiswa (Andi)'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Laporan "Meja Dosen Patah" kini berstatus Diproses.',
        ),
        findsOneWidget,
      );

      // Mark all read clears unread action.
      await tester.tap(find.text('Tandai dibaca'));
      await tester.pumpAndSettle();
      expect(find.text('Tandai dibaca'), findsNothing);
    },
  );
}
