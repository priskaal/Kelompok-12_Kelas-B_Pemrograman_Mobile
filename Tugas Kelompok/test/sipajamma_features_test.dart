import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixcampus/app.dart';
import 'package:fixcampus/core/widgets/app_logo.dart';
import 'package:fixcampus/features/auth/data/auth_repository.dart';
import 'package:fixcampus/features/auth/data/mock_auth_repository.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/notifications/data/mock_notification_repository.dart';
import 'package:fixcampus/features/notifications/services/local_notification_service.dart';
import 'package:fixcampus/features/reports/screens/student/create_report_screen.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:fixcampus/features/reports/widgets/location_picker_section.dart';
import 'package:fixcampus/features/reports/widgets/report_map_preview.dart';
import 'package:fixcampus/features/reports/widgets/status_update_sheet.dart';

final String _tinyPngBase64 = base64Encode(
  Uint8List.fromList([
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
  ]),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocationPickerSection.disableMapTiles = true;
    ReportMapPreview.disableMapTiles = true;
  });

  tearDown(() {
    LocationPickerSection.disableMapTiles = false;
    ReportMapPreview.disableMapTiles = false;
    LocationPickerSection.debugLocationFetcher = null;
    LocationPickerSection.debugReverseGeocoder = null;
    ReportMapPreview.debugUrlLauncher = null;
    CreateReportScreen.debugPhotoPicker = null;
    StatusUpdateSheetHooks.debugProofPicker = null;
  });

  test('Public registration blocks UserRole.admin at repository boundary', () {
    final authRepo = MockAuthRepository();
    addTearDown(authRepo.dispose);

    expect(
      () => authRepo.register(
        name: 'Fake Admin',
        email: 'fake@unhas.ac.id',
        password: r'Demo123!',
        role: UserRole.admin,
        academicId: '12345678',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  testWidgets(
    'Lecturer registration, anonymous report with GPS/Google Maps, simplified profile, and Admin completion proof',
    (tester) async {
      final authRepo = MockAuthRepository();
      String? currentUid;
      authRepo.watchSession().listen((u) => currentUid = u?.uid);
      final reportRepo = MockReportRepository(
        currentUserIdProvider: () => currentUid,
      );
      final notifRepo = MockNotificationRepository();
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
          localNotificationService: LocalNotificationService(enabled: false),
          isMockMode: true,
        ),
      );
      await tester.pumpAndSettle();

      // Official logo present on Login.
      expect(find.byType(AppLogo), findsOneWidget);

      // Go to Register screen -> Official logo + Mahasiswa/Dosen segmented selector.
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.text('NIM *'), findsOneWidget);
      expect(find.text('Admin'), findsNothing);

      // Switch to Dosen -> field becomes NIP / NIDN *.
      await tester.tap(find.text('Dosen'));
      await tester.pumpAndSettle();
      expect(find.text('NIP / NIDN *'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lengkap'),
        'Dr. Hendra Wijaya',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'NIP / NIDN *'),
        '198001012005011001',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'hendra@unhas.ac.id',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kata Sandi'),
        r'Dosen123!',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi Kata Sandi'),
        r'Dosen123!',
      );
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Lecturer lands on reporter dashboard with official logo in navbar.
      expect(find.text('Halo, Dr.!'), findsOneWidget);
      expect(find.byType(AppLogo), findsOneWidget);

      // Profile shows NIP/NIDN, Nama, Email, Nomor Telepon, Fakultas, and Departemen.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('198001012005011001'), findsOneWidget);
      expect(find.text('Dr. Hendra Wijaya'), findsAtLeastNWidgets(1));
      expect(find.text('hendra@unhas.ac.id'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Nomor Telepon'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Nomor Telepon'), findsOneWidget);
      expect(find.text('Fakultas'), findsOneWidget);

      // Verify Edit Biodata shows "Informasi Akun" without "(Read-only)" or "Role Pengguna".
      await tester.ensureVisible(find.text('Ubah'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Informasi Akun'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Informasi Akun'), findsOneWidget);
      expect(find.text('Informasi Akun (Read-only)'), findsNothing);
      expect(find.text('Role Pengguna'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Go to Beranda -> tap + to create an anonymous report with geolocation.
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Buat Laporan'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Laporan *'),
        'AC Lab Komputer Mati Total',
      );
      await tester.tap(find.text('Pilih kategori kerusakan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elektronik').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi *'),
        'Gedung CSA Lantai 2',
      );

      // Denied location permission shows graceful notice without crashing.
      LocationPickerSection.debugLocationFetcher = () async => null;
      await tester.ensureVisible(find.text('Gunakan Lokasi Saya'));
      await tester.tap(find.text('Gunakan Lokasi Saya'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Izin lokasi ditolak'), findsOneWidget);

      // Interactive map picker + reverse geocoding sets readable address + coords.
      LocationPickerSection.debugReverseGeocoder = (lat, lng) async =>
          'Jl. Perintis Kemerdekaan KM 10, Tamalanrea, Makassar';
      await tester.ensureVisible(find.text('Pilih Lokasi pada Peta'));
      await tester.tap(find.text('Pilih Lokasi pada Peta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unhas Tamalanrea'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Lokasi'));
      await tester.pumpAndSettle();
      expect(
        find.text('Jl. Perintis Kemerdekaan KM 10, Tamalanrea, Makassar'),
        findsOneWidget,
      );

      // GPS button also updates coordinates cleanly.
      LocationPickerSection.debugLocationFetcher = () async =>
          (latitude: -5.1319, longitude: 119.4883);
      await tester.ensureVisible(find.text('Gunakan Lokasi Saya'));
      await tester.tap(find.text('Gunakan Lokasi Saya'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Latitude: -5.131900'), findsOneWidget);
      expect(find.textContaining('Longitude: 119.488300'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Kerusakan *'),
        'Pendingin ruangan laboratorium tidak menyala sejak pagi.',
      );

      CreateReportScreen.debugPhotoPicker = () async => _tinyPngBase64;
      await tester.ensureVisible(find.text('Tambah Foto Kerusakan'));
      await tester.tap(find.text('Tambah Foto Kerusakan'));
      await tester.pumpAndSettle();

      // Enable anonymous option & verify admin accountability explanation.
      await tester.ensureVisible(find.text('Kirim sebagai anonim'));
      expect(
        find.textContaining('hanya terlihat oleh admin untuk akuntabilitas'),
        findsOneWidget,
      );
      await tester.tap(find.text('Kirim sebagai anonim'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Kirim Laporan'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Public Laporan Kampus shows Anonim instead of Dr. Hendra Wijaya.
      await tester.tap(find.text('Laporan Kampus'));
      await tester.pumpAndSettle();
      expect(find.text('AC Lab Komputer Mati Total'), findsOneWidget);
      expect(find.text('Anonim'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Dr. Hendra Wijaya'), findsNothing);

      // Real-time case-insensitive search by description + category bottom sheet + Reset Filter.
      await tester.enterText(find.byType(TextField).last, 'LABORATORIUM');
      await tester.pumpAndSettle();
      expect(find.text('AC Lab Komputer Mati Total'), findsOneWidget);
      expect(find.textContaining('Menampilkan 1 dari'), findsOneWidget);

      // Filter Kategori via bottom sheet.
      await tester.tap(find.text('Kategori'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sanitasi').last);
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada laporan yang sesuai.'), findsOneWidget);

      await tester.tap(find.text('Reset Filter').last);
      await tester.pumpAndSettle();
      expect(find.text('AC Lab Komputer Mati Total'), findsOneWidget);

      // Log out Lecturer and log in as Admin.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Keluar'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('Admin Fasilitas'));
      await tester.tap(find.text('Admin Fasilitas'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Admin opens the anonymous report -> sees real reporter, address, & Google Maps link.
      await tester.tap(find.text('AC Lab Komputer Mati Total'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Dikirim anonim'), findsOneWidget);
      expect(
        find.text('Jl. Perintis Kemerdekaan KM 10, Tamalanrea, Makassar'),
        findsAtLeastNWidgets(1),
      );

      Uri? launchedUri;
      ReportMapPreview.debugUrlLauncher = (uri) async {
        launchedUri = uri;
        return true;
      };
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buka di Google Maps'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka di Google Maps'));
      await tester.pumpAndSettle();
      expect(
        launchedUri.toString(),
        'https://www.google.com/maps?q=-5.1319,119.4883',
      );

      // Admin updates status to Selesai -> proof photo is mandatory.
      await tester.tap(find.text('Perbarui Status'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Selesai').last);
      await tester.tap(find.text('Selesai').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Foto bukti penyelesaian wajib diunggah'),
        findsOneWidget,
      );

      StatusUpdateSheetHooks.debugProofPicker = () async => _tinyPngBase64;
      await tester.ensureVisible(find.text('Unggah Bukti Perbaikan'));
      await tester.tap(find.text('Unggah Bukti Perbaikan'));
      await tester.pumpAndSettle();
      expect(find.text('Ganti Foto'), findsOneWidget);

      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Bukti Penyelesaian card is visible on detail screen.
      await tester.scrollUntilVisible(
        find.text('Bukti Penyelesaian'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Bukti Penyelesaian'), findsOneWidget);
    },
  );

  testWidgets(
    'AppLogo switches transparent PNG assets for light, dark, and icon-only modes',
    (tester) async {
      String? assetName() {
        final image = tester.widget<Image>(find.byType(Image).first).image;
        if (image is AssetImage) return image.assetName;
        return null;
      }

      await tester.pumpWidget(
        const MaterialApp(
          themeMode: ThemeMode.light,
          home: Scaffold(body: Center(child: AppLogo(size: 100))),
        ),
      );
      expect(assetName(), 'assets/branding/logo-full.png');

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(body: Center(child: AppLogo(size: 100))),
        ),
      );
      await tester.pumpAndSettle();
      expect(assetName(), 'assets/branding/logo-full-dark.png');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: AppLogo(size: 32, showWordmark: false)),
          ),
        ),
      );
      expect(assetName(), 'assets/branding/logo-icon.png');
    },
  );
}
