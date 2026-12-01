import 'dart:convert';

import 'package:fixcampus/app.dart';
import 'package:fixcampus/features/auth/data/mock_auth_repository.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:fixcampus/features/reports/screens/student/create_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Valid 1x1 transparent PNG encoded as base64 for widget tests.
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  Widget buildTestApp() {
    final authRepo = MockAuthRepository();
    String? currentUid;
    final reportRepo = MockReportRepository(
      currentUserIdProvider: () => currentUid,
    );
    authRepo.watchSession().listen((user) {
      currentUid = user?.uid;
    });
    return FixCampusApp(
      authRepository: authRepo,
      reportRepository: reportRepo,
      isMockMode: true,
    );
  }

  testWidgets(
    'W01 & W02 & W03 & W04 - Student login, create report, filter, detail',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // W01: Invalid login submit shows validation messages.
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

      // Quick-fill student demo & sign in.
      await tester.ensureVisible(find.text('Mahasiswa (Andi)'));
      await tester.tap(find.text('Mahasiswa (Andi)'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // W07: Redirected to Student Dashboard.
      expect(find.text('Halo, Andi!'), findsOneWidget);
      expect(find.byTooltip('Buat Laporan'), findsOneWidget);

      // W02: Open Create Report and submit valid report.
      await tester.tap(find.byTooltip('Buat Laporan'));
      await tester.pumpAndSettle();
      expect(find.text('Kirim Laporan'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Laporan *'),
        'Pintu Kelas Rusak',
      );
      await tester.tap(find.text('Pilih kategori kerusakan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Infrastruktur').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi *'),
        'Gedung C, Ruang 301',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Kerusakan *'),
        'Engsel pintu kelas bagian atas terlepas sehingga sulit ditutup.',
      );

      // Submitting without photo shows mandatory error.
      await tester.ensureVisible(find.text('Kirim Laporan'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle();
      expect(find.text('Foto kerusakan wajib dilampirkan.'), findsOneWidget);

      // Attach sample photo via test hook and submit.
      CreateReportScreen.debugPhotoPicker = () async => _samplePhotoBase64;
      addTearDown(() => CreateReportScreen.debugPhotoPicker = null);
      await tester.ensureVisible(find.text('Tambah Foto Kerusakan'));
      await tester.tap(find.text('Tambah Foto Kerusakan'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Kirim Laporan'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Navigates to Laporan Saya with success snackbar.
      expect(find.text('Laporan Saya'), findsOneWidget);
      expect(find.text('Laporan berhasil dikirim.'), findsOneWidget);
      expect(find.text('Pintu Kelas Rusak'), findsOneWidget);

      // W03: Filter by Selesai.
      await tester.tap(find.text('Selesai').first);
      await tester.pumpAndSettle();
      expect(find.text('Lampu Koridor Rusak'), findsOneWidget);
      expect(find.text('Pintu Kelas Rusak'), findsNothing);

      // W04: Open detail and verify student cannot edit status.
      await tester.tap(find.text('Lampu Koridor Rusak'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Laporan'), findsOneWidget);
      expect(find.text('Progres Penanganan'), findsOneWidget);
      expect(find.text('Perbarui Status'), findsNothing);
    },
  );

  testWidgets(
    'W05 & W06 & W07 - Admin status update and small viewport smoke',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: buildTestApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Sign in as Admin.
      await tester.ensureVisible(find.text('Admin Fasilitas'));
      await tester.tap(find.text('Admin Fasilitas'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.text('Dashboard Admin'), findsOneWidget);

      // Open Laporan tab (middle nav) and tap a report.
      await tester.tap(find.text('Laporan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proyektor Tidak Berfungsi'));
      await tester.pumpAndSettle();

      // W05: Open Perbarui Status sheet, verify Simpan disabled initially, then update.
      await tester.tap(find.text('Perbarui Status'));
      await tester.pumpAndSettle();

      final saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Simpan'),
      );
      expect(saveButton.onPressed, isNull);

      await tester.tap(find.text('Diproses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.text('Status laporan berhasil diperbarui.'), findsOneWidget);
    },
  );
}
