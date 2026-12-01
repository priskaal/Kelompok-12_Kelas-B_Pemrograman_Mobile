import 'dart:async';

import '../models/facility_report.dart';
import 'report_repository.dart';

/// In-memory development mock implementation of [ReportRepository].
///
/// Seeded with the coherent fictional dataset from specification §3.6.
class MockReportRepository implements ReportRepository {
  MockReportRepository({required String? Function() currentUserIdProvider})
    : _currentUserIdProvider = currentUserIdProvider {
    _controller = StreamController<List<FacilityReport>>.broadcast();
  }

  final String? Function() _currentUserIdProvider;
  late final StreamController<List<FacilityReport>> _controller;

  final List<FacilityReport> _reports = [
    FacilityReport(
      id: 'rep-001',
      userId: 'mock-student-1',
      reporterName: 'Andi Pratama',
      title: 'AC Ruang 201 Tidak Menyala',
      category: ReportCategory.electronics,
      location: 'Gedung A, Ruang 201',
      description: 'Unit AC di bagian depan kelas tidak mengeluarkan udara dingin sejak pagi meskipun lampu indikator menyala.',
      status: ReportStatus.inProgress,
      createdAt: DateTime(2026, 11, 26, 9, 15),
      updatedAt: DateTime(2026, 11, 27, 11, 0),
    ),
    FacilityReport(
      id: 'rep-002',
      userId: 'mock-student-1',
      reporterName: 'Andi Pratama',
      title: 'Proyektor Tidak Berfungsi',
      category: ReportCategory.electronics,
      location: 'Gedung B, Ruang 103',
      description: 'Proyektor tidak menampilkan gambar saat dihubungkan dengan kabel HDMI maupun VGA dari podium.',
      status: ReportStatus.submitted,
      createdAt: DateTime(2026, 11, 28, 8, 30),
      updatedAt: DateTime(2026, 11, 28, 8, 30),
    ),
    FacilityReport(
      id: 'rep-003',
      userId: 'mock-student-1',
      reporterName: 'Andi Pratama',
      title: 'Lampu Koridor Rusak',
      category: ReportCategory.electrical,
      location: 'Gedung C, Lantai 2',
      description: 'Dua lampu di koridor barat berkedip terus-menerus dan padam saat sore hari.',
      status: ReportStatus.resolved,
      createdAt: DateTime(2026, 11, 22, 14, 10),
      updatedAt: DateTime(2026, 11, 24, 16, 45),
    ),
    FacilityReport(
      id: 'rep-004',
      userId: 'mock-student-2',
      reporterName: 'Siti Rahma',
      title: 'Kursi Kelas Rusak',
      category: ReportCategory.furniture,
      location: 'Gedung A, Ruang 105',
      description: 'Tiga kursi kuliah di baris belakang memiliki sandaran yang patah dan bautnya lepas.',
      status: ReportStatus.submitted,
      createdAt: DateTime(2026, 11, 27, 13, 20),
      updatedAt: DateTime(2026, 11, 27, 13, 20),
    ),
    FacilityReport(
      id: 'rep-005',
      userId: 'mock-student-2',
      reporterName: 'Siti Rahma',
      title: 'Keran Toilet Bocor',
      category: ReportCategory.sanitation,
      location: 'Gedung D, Toilet Lantai 1',
      description: 'Keran wastafel sebelah kiri terus meneteskan air meski sudah diputar penuh.',
      status: ReportStatus.inProgress,
      createdAt: DateTime(2026, 11, 25, 10, 5),
      updatedAt: DateTime(2026, 11, 26, 15, 40),
    ),
  ];

  List<FacilityReport> _sortedCopy({
    String? filterUid,
    bool stripReporter = false,
  }) {
    final items =
        (filterUid == null
                ? List<FacilityReport>.from(_reports)
                : _reports.where((r) => r.userId == filterUid).toList())
            .map(
              (r) => stripReporter
                  ? FacilityReport(
                      id: r.id,
                      userId: r.userId,
                      title: r.title,
                      category: r.category,
                      location: r.location,
                      description: r.description,
                      status: r.status,
                      createdAt: r.createdAt,
                      updatedAt: r.updatedAt,
                      photoBase64: r.photoBase64,
                      isAnonymous: r.isAnonymous,
                      latitude: r.latitude,
                      longitude: r.longitude,
                      address: r.address,
                      resolutionPhotoBase64: r.resolutionPhotoBase64,
                    )
                  : r,
            )
            .toList();
    items.sort((a, b) {
      final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return items;
  }

  @override
  Stream<List<FacilityReport>> watchMyReports(String uid) async* {
    yield _sortedCopy(filterUid: uid);
    await for (final _ in _controller.stream) {
      yield _sortedCopy(filterUid: uid);
    }
  }

  @override
  Stream<List<FacilityReport>> watchCampusReports() async* {
    yield _sortedCopy(stripReporter: true);
    await for (final _ in _controller.stream) {
      yield _sortedCopy(stripReporter: true);
    }
  }

  @override
  Stream<List<FacilityReport>> watchAllReports() async* {
    yield _sortedCopy();
    await for (final _ in _controller.stream) {
      yield _sortedCopy();
    }
  }

  @override
  Future<String> createReport(ReportDraft draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final uid = _currentUserIdProvider();
    if (uid == null || uid.isEmpty) {
      throw const ReportFailure('Sesi tidak valid. Silakan masuk kembali.');
    }
    final now = DateTime.now();
    final id = 'rep-${(_reports.length + 1).toString().padLeft(3, '0')}';
    _reports.add(
      FacilityReport(
        id: id,
        userId: uid,
        title: draft.title.trim(),
        category: draft.category,
        location: draft.location.trim(),
        description: draft.description.trim(),
        status: ReportStatus.submitted,
        createdAt: now,
        updatedAt: now,
        photoBase64: draft.photoBase64,
        isAnonymous: draft.isAnonymous,
        latitude: draft.latitude,
        longitude: draft.longitude,
        address: draft.address?.trim(),
      ),
    );
    _controller.add(_sortedCopy());
    return id;
  }

  @override
  Future<void> updateStatus(
    String reportId,
    ReportStatus status, {
    String? resolutionPhotoBase64,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) {
      throw const ReportFailure('Laporan tidak ditemukan.');
    }
    _reports[index] = _reports[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
      resolutionPhotoBase64:
          (resolutionPhotoBase64 != null && resolutionPhotoBase64.isNotEmpty)
          ? resolutionPhotoBase64
          : null,
    );
    _controller.add(_sortedCopy());
  }

  void dispose() {
    _controller.close();
  }
}
