import 'dart:async';

import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/reports/data/mock_report_repository.dart';
import 'package:fixcampus/features/reports/data/report_repository.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _ControlledReportRepository implements ReportRepository {
  Completer<String>? pendingCreate;
  int createCalls = 0;

  @override
  Stream<List<FacilityReport>> watchMyReports(String uid) =>
      Stream.value(const []);

  @override
  Stream<List<FacilityReport>> watchCampusReports() => Stream.value(const []);

  @override
  Stream<List<FacilityReport>> watchAllReports() => Stream.value(const []);

  @override
  Future<String> createReport(ReportDraft draft) {
    createCalls++;
    pendingCreate = Completer<String>();
    return pendingCreate!.future;
  }

  @override
  Future<void> updateStatus(
    String reportId,
    ReportStatus status, {
    String? resolutionPhotoBase64,
  }) async {}
}

void main() {
  group('U03 - Report filters and summary counts', () {
    test(
      'derives totals from unfiltered list while applying combined filters',
      () async {
        final repo = MockReportRepository(
          currentUserIdProvider: () => 'mock-admin-1',
        );
        final provider = ReportProvider(repository: repo);
        addTearDown(() {
          provider.dispose();
          repo.dispose();
        });

        provider.syncSession(
          const AppUser(
            uid: 'mock-admin-1',
            name: 'Admin Fasilitas',
            email: 'admin@fixcampus.test',
            role: UserRole.admin,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(provider.totalCount, 5);
        expect(provider.submittedCount, 2);
        expect(provider.inProgressCount, 2);
        expect(provider.resolvedCount, 1);

        provider.setStatusFilter(ReportStatus.inProgress);
        provider.setCategoryFilter(ReportCategory.electronics);
        expect(provider.filteredReports.length, 1);
        expect(provider.filteredReports.first.id, 'rep-001');
        // Totals remain derived from unfiltered authorized list.
        expect(provider.totalCount, 5);

        provider.setSearchQuery('Siti');
        expect(provider.filteredReports, isEmpty);

        provider.clearFilters();
        expect(provider.filteredReports.length, 5);
      },
    );
  });

  group('U04 - Provider loading/error and duplicate submission guard', () {
    test(
      'prevents concurrent duplicate createReport calls and clears busy state',
      () async {
        final repo = _ControlledReportRepository();
        final provider = ReportProvider(repository: repo);
        addTearDown(provider.dispose);

        const draft = ReportDraft(
          title: 'Lampu Mati',
          category: ReportCategory.electrical,
          location: 'Gedung A',
          description: 'Lampu ruang kelas mati total sejak pagi.',
        );

        final first = provider.createReport(draft);
        expect(provider.isSubmitting, isTrue);

        final duplicate = await provider.createReport(draft);
        expect(duplicate, isNull);
        expect(repo.createCalls, 1);

        repo.pendingCreate!.complete('rep-new');
        expect(await first, 'rep-new');
        expect(provider.isSubmitting, isFalse);
      },
    );
  });

  group('U05 - Account switching clears prior user state', () {
    test(
      'clears student A reports when signing out and switching to student B',
      () async {
        String? activeUid = 'mock-student-1';
        final repo = MockReportRepository(
          currentUserIdProvider: () => activeUid,
        );
        final provider = ReportProvider(repository: repo);
        addTearDown(() {
          provider.dispose();
          repo.dispose();
        });

        provider.syncSession(
          const AppUser(
            uid: 'mock-student-1',
            name: 'Andi Pratama',
            email: 'student@fixcampus.test',
            role: UserRole.student,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          provider.allReports.every((r) => r.userId == 'mock-student-1'),
          isTrue,
        );
        expect(provider.totalCount, 3);

        activeUid = null;
        provider.syncSession(null);
        expect(provider.allReports, isEmpty);
        expect(provider.totalCount, 0);

        activeUid = 'mock-student-2';
        provider.syncSession(
          const AppUser(
            uid: 'mock-student-2',
            name: 'Siti Rahma',
            email: 'student2@fixcampus.test',
            role: UserRole.student,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          provider.allReports.every((r) => r.userId == 'mock-student-2'),
          isTrue,
        );
        expect(provider.totalCount, 2);
      },
    );
  });
}
