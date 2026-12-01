import 'package:fixcampus/app.dart';
import 'package:fixcampus/core/utils/validators.dart';
import 'package:fixcampus/core/widgets/app_logo.dart';
import 'package:fixcampus/features/auth/data/mock_auth_repository.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('U01 - Validators', () {
    test('rejects invalid and accepts valid user/report inputs', () {
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Andi Pratama'), isNull);

      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('andi@kampus.ac.id'), isNull);

      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('Demo123!'), isNull);
      expect(Validators.confirmPassword('different', 'Demo123!'), isNotNull);
      expect(Validators.confirmPassword('Demo123!', 'Demo123!'), isNull);

      expect(Validators.reportTitle('AC'), isNotNull);
      expect(Validators.reportTitle('AC Ruang 201 Rusak'), isNull);

      expect(Validators.reportLocation('R1'), isNotNull);
      expect(Validators.reportLocation('Gedung A, Ruang 201'), isNull);

      expect(Validators.reportDescription('Pendek'), isNotNull);
      expect(
        Validators.reportDescription('AC tidak dingin sejak pagi hari.'),
        isNull,
      );
    });
  });

  group('U02 - Canonical Enums', () {
    test('parses UserRole and ReportStatus strictly', () {
      expect(UserRole.fromKey('student'), UserRole.student);
      expect(UserRole.fromKey('admin'), UserRole.admin);
      expect(() => UserRole.fromKey('superadmin'), throwsFormatException);

      expect(ReportStatus.fromKey('submitted'), ReportStatus.submitted);
      expect(ReportStatus.fromKey('in_progress'), ReportStatus.inProgress);
      expect(ReportStatus.fromKey('resolved'), ReportStatus.resolved);
      expect(() => ReportStatus.fromKey('unknown'), throwsFormatException);
    });

    test('parses ReportCategory and falls back to other', () {
      expect(ReportCategory.fromKey('electronics'), ReportCategory.electronics);
      expect(ReportCategory.fromKey('sanitation'), ReportCategory.sanitation);
      expect(ReportCategory.fromKey('unknown_key'), ReportCategory.other);
    });
  });

  group('U06 - Mock cross-role workflow', () {
    test('student creates report and admin updates status', () async {
      final authRepo = MockAuthRepository();
      final reportRepo = MockReportRepository(
        currentUserIdProvider: () => 'mock-student-1',
      );
      addTearDown(() {
        authRepo.dispose();
        reportRepo.dispose();
      });

      final createdId = await reportRepo.createReport(
        const ReportDraft(
          title: 'Kipas Angin Mati',
          category: ReportCategory.electrical,
          location: 'Gedung B, Ruang 202',
          description:
              'Kipas angin dinding tidak berputar saat sakelar dinyalakan.',
        ),
      );

      final beforeUpdate = await reportRepo
          .watchMyReports('mock-student-1')
          .first;
      expect(
        beforeUpdate.any(
          (r) => r.id == createdId && r.status == ReportStatus.submitted,
        ),
        isTrue,
      );

      await reportRepo.updateStatus(createdId, ReportStatus.resolved);
      final afterUpdate = await reportRepo
          .watchMyReports('mock-student-1')
          .first;
      final updated = afterUpdate.firstWhere((r) => r.id == createdId);
      expect(updated.status, ReportStatus.resolved);
    });
  });

  group('Phase A Smoke - App boot and routing', () {
    testWidgets('boots to Login screen when signed out', (tester) async {
      await tester.pumpWidget(const FixCampusApp(isMockMode: true));
      await tester.pumpAndSettle();

      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.bySemanticsLabel('SiPajamma'), findsAtLeastNWidgets(1));
      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
    });
  });
}
