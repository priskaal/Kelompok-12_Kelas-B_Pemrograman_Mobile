import '../models/facility_report.dart';

/// Report repository exception with user-friendly Indonesian message.
class ReportFailure implements Exception {
  const ReportFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Contract for facility report streams and mutations (Owner: Member 3).
abstract class ReportRepository {
  /// Streams reports owned by [uid], ordered newest first.
  Stream<List<FacilityReport>> watchMyReports(String uid);

  /// Streams public campus reports for authenticated students without exposing
  /// private reporter profiles, ordered newest first.
  Stream<List<FacilityReport>> watchCampusReports();

  /// Streams all reports for administrators (including reporter display name),
  /// ordered newest first.
  Stream<List<FacilityReport>> watchAllReports();

  /// Creates a report owned by the currently authenticated student with initial
  /// `submitted` status, returning the created report ID.
  Future<String> createReport(ReportDraft draft);

  /// Updates [status] for [reportId] (admin only), optionally attaching [resolutionPhotoBase64].
  Future<void> updateStatus(
    String reportId,
    ReportStatus status, {
    String? resolutionPhotoBase64,
  });
}
