import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fixcampus/features/reports/data/report_repository.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Cloud Firestore implementation of [ReportRepository] (Owner: Member 3).
class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final Map<String, String> _reporterNameCache = {};

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<List<FacilityReport>> watchMyReports(String uid) {
    return _reports
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<FacilityReport>> watchCampusReports() {
    return _reports
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<FacilityReport>> watchAllReports() {
    return _reports.orderBy('createdAt', descending: true).snapshots().asyncMap(
      (snapshot) async {
        final docs = snapshot.docs;
        final missingUids = docs
            .map((d) => d.data()['userId'] as String?)
            .whereType<String>()
            .where((uid) => !_reporterNameCache.containsKey(uid))
            .toSet();

        for (final uid in missingUids) {
          try {
            final userDoc = await _users.doc(uid).get();
            final name = userDoc.data()?['name'] as String?;
            if (name != null && name.trim().isNotEmpty) {
              _reporterNameCache[uid] = name.trim();
            }
          } catch (_) {
            // Fall back to UID display when profile lookup is unavailable.
          }
        }

        return docs
            .map(
              (doc) => _fromFirestore(
                doc.id,
                doc.data(),
                reporterName:
                    _reporterNameCache[doc.data()['userId'] as String?],
              ),
            )
            .toList();
      },
    );
  }

  @override
  Future<String> createReport(ReportDraft draft) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const ReportFailure('Sesi tidak valid. Silakan masuk kembali.');
    }

    try {
      final docRef = _reports.doc();
      final hasCoords = draft.latitude != null && draft.longitude != null;
      final trimmedAddress = draft.address?.trim() ?? '';
      await docRef.set({
        'userId': uid,
        'title': draft.title.trim(),
        'category': draft.category.key,
        'location': draft.location.trim(),
        'description': draft.description.trim(),
        'status': ReportStatus.submitted.key,
        'isAnonymous': draft.isAnonymous,
        if (hasCoords) 'latitude': draft.latitude,
        if (hasCoords) 'longitude': draft.longitude,
        if (trimmedAddress.isNotEmpty) 'address': trimmedAddress,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        if (draft.photoBase64 != null && draft.photoBase64!.isNotEmpty)
          'photoBase64': draft.photoBase64,
      });
      return docRef.id;
    } on FirebaseException catch (e) {
      throw ReportFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  @override
  Future<void> updateStatus(
    String reportId,
    ReportStatus status, {
    String? resolutionPhotoBase64,
  }) async {
    try {
      final hasResolutionPhoto =
          resolutionPhotoBase64 != null && resolutionPhotoBase64.isNotEmpty;
      await _reports.doc(reportId).update({
        'status': status.key,
        'updatedAt': FieldValue.serverTimestamp(),
        if (hasResolutionPhoto) 'resolutionPhotoBase64': resolutionPhotoBase64,
      });
    } on FirebaseException catch (e) {
      throw ReportFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  FacilityReport _fromFirestore(
    String id,
    Map<String, dynamic> data, {
    String? reporterName,
  }) {
    final createdAtRaw = data['createdAt'];
    final updatedAtRaw = data['updatedAt'];
    final latRaw = data['latitude'];
    final lngRaw = data['longitude'];
    return FacilityReport(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      category: ReportCategory.fromKey(data['category'] as String?),
      location: (data['location'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      status: ReportStatus.fromKey(data['status'] as String?),
      createdAt: createdAtRaw is Timestamp ? createdAtRaw.toDate() : null,
      updatedAt: updatedAtRaw is Timestamp ? updatedAtRaw.toDate() : null,
      reporterName: reporterName,
      photoBase64: data['photoBase64'] as String?,
      isAnonymous: (data['isAnonymous'] as bool?) ?? false,
      latitude: latRaw is num ? latRaw.toDouble() : null,
      longitude: lngRaw is num ? lngRaw.toDouble() : null,
      address: data['address'] as String?,
      resolutionPhotoBase64: data['resolutionPhotoBase64'] as String?,
    );
  }

  String _mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Anda tidak memiliki izin untuk melakukan tindakan ini.';
      case 'not-found':
        return 'Laporan tidak ditemukan.';
      case 'unavailable':
        return 'Koneksi bermasalah. Coba lagi.';
      default:
        return 'Gagal memproses data laporan. Coba lagi.';
    }
  }
}
