import 'dart:convert';

import 'package:fixcampus/app.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/theme/theme_provider.dart';
import 'package:fixcampus/features/auth/data/mock_auth_repository.dart';
import 'package:fixcampus/features/profile/screens/profile_screen.dart';
import 'package:fixcampus/features/profile/widgets/profile_avatar.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _sampleAvatarBase64 = base64Encode(const [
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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildApp({MockAuthRepository? authRepo}) {
    final auth = authRepo ?? MockAuthRepository();
    String? currentUid;
    final reports = MockReportRepository(
      currentUserIdProvider: () => currentUid,
    );
    auth.watchSession().listen((u) => currentUid = u?.uid);
    return FixCampusApp(
      authRepository: auth,
      reportRepository: reports,
      isMockMode: true,
    );
  }

  test('ThemeProvider persists dark mode preference across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ThemeProvider();
    await first.load();
    expect(first.isDarkMode, isFalse);

    await first.toggleDarkMode(true);
    expect(first.isDarkMode, isTrue);

    final second = ThemeProvider();
    await second.load();
    expect(second.isDarkMode, isTrue);
  });

  testWidgets(
    'Dark mode toggle updates AdminDashboard with readable contrast',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Admin Fasilitas'));
      await tester.tap(find.text('Admin Fasilitas'));
      await tester.pump();
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Verify Total Laporan label is present and not truncated/overflowing.
      expect(find.text('Total Laporan'), findsOneWidget);

      // Go to Profile and enable Dark Mode.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Warna Avatar:'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Mode Gelap'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mode Gelap'));
      await tester.pumpAndSettle();

      // Switch back to Admin Dashboard and verify dark scaffold background.
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(
        Theme.of(tester.element(find.text('Total Laporan'))).brightness,
        Brightness.dark,
      );
      expect(
        Theme.of(tester.element(find.text('Total Laporan')))
            .scaffoldBackgroundColor,
        AppColors.darkBackground,
      );
      expect(scaffold, isNotNull);
    },
  );

  testWidgets('Student Edit Biodata and Profile Photo upload/delete flow', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mahasiswa (Andi)'));
    await tester.tap(find.text('Mahasiswa (Andi)'));
    await tester.pump();
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    // Open Edit Biodata via Ubah button -> student fields visible, admin fields hidden.
    await tester.scrollUntilVisible(
      find.text('Ubah'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Ubah'));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Akademik'), findsOneWidget);
    expect(find.text('Informasi Kepegawaian'), findsNothing);

    // Invalid phone validation.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor Telepon / WhatsApp'),
      '123',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Nomor telepon harus 8–15 digit angka.'), findsOneWidget);

    // Enter valid phone and update display name.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor Telepon / WhatsApp'),
      '081234567890',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Panggilan / Tampilan'),
      'Andi P',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text('Biodata berhasil diperbarui.'), findsOneWidget);
    expect(find.text('220101001'), findsOneWidget);

    // Scroll back to top of ProfileScreen so header & ProfileAvatar are visible.
    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(find.text('Andi P'), findsOneWidget);

    // Profile photo upload & remove via test hook.
    ProfileScreen.debugPhotoPicker = () async => _sampleAvatarBase64;
    addTearDown(() => ProfileScreen.debugPhotoPicker = null);

    await tester.tap(find.byType(ProfileAvatar));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Foto Profil'), findsNothing);
    await tester.tap(find.text('Pilih dari Galeri'));
    await tester.pumpAndSettle();

    expect(find.text('Pratinjau Foto Profil'), findsOneWidget);
    await tester.tap(find.text('Simpan Foto'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Foto profil berhasil diperbarui.'), findsOneWidget);

    // Now Hapus Foto Profil is available.
    await tester.tap(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Foto Profil'), findsOneWidget);
    await tester.tap(find.text('Hapus Foto Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Foto profil berhasil dihapus.'), findsOneWidget);
  });
}
