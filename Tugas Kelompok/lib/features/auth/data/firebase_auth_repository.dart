import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fixcampus/features/auth/data/auth_repository.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';

/// Firebase Authentication + Cloud Firestore profile implementation of [AuthRepository]
/// (Owner: Member 1).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final StreamController<AppUser?> _manualSessionController =
      StreamController<AppUser?>.broadcast();

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> watchSession() {
    late final StreamController<AppUser?> controller;
    StreamSubscription<User?>? authSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? profileSub;
    StreamSubscription<AppUser?>? manualSub;

    controller = StreamController<AppUser?>(
      onListen: () {
        manualSub = _manualSessionController.stream.listen((user) {
          if (!controller.isClosed) {
            controller.add(user);
          }
        });

        authSub = _auth.authStateChanges().listen((firebaseUser) {
          profileSub?.cancel();
          profileSub = null;

          if (firebaseUser == null) {
            if (!controller.isClosed) controller.add(null);
            return;
          }

          profileSub = _users
              .doc(firebaseUser.uid)
              .snapshots()
              .listen(
                (snapshot) {
                  if (controller.isClosed) return;
                  final data = snapshot.data();
                  if (!snapshot.exists || data == null) {
                    return;
                  }
                  try {
                    controller.add(_fromFirestore(snapshot.id, data));
                  } on FormatException catch (e) {
                    controller.addError(AuthFailure(e.message));
                  }
                },
                onError: (Object error) {
                  if (controller.isClosed) return;
                  if (error is FirebaseException) {
                    controller.addError(
                      AuthFailure(
                        _mapFirestoreError(error.code),
                        code: error.code,
                      ),
                    );
                  } else {
                    controller.addError(
                      const AuthFailure('Gagal memuat profil pengguna.'),
                    );
                  }
                },
              );
        });
      },
      onCancel: () async {
        await profileSub?.cancel();
        await authSub?.cancel();
        await manualSub?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Gagal masuk. Silakan coba lagi.');
      }

      final snapshot = await _users.doc(user.uid).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        await _auth.signOut();
        throw const AuthFailure(
          'Profil akun belum tersedia di database. Hubungi admin.',
        );
      }

      final appUser = _fromFirestore(snapshot.id, data);
      _manualSessionController.add(appUser);
    } on AuthFailure {
      rethrow;
    } on FormatException catch (e) {
      await _auth.signOut();
      throw AuthFailure(e.message);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapAuthError(e.code), code: e.code);
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.student,
    String? academicId,
  }) async {
    if (role == UserRole.admin) {
      throw const AuthFailure(
        'Registrasi publik hanya tersedia untuk Mahasiswa dan Dosen.',
      );
    }
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedAcademicId = academicId?.trim() ?? '';
    if (trimmedAcademicId.isEmpty) {
      throw AuthFailure(
        role == UserRole.lecturer
            ? 'NIP/NIDN wajib diisi.'
            : 'NIM wajib diisi.',
      );
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Gagal membuat akun pengguna.');
      }

      final docRef = _users.doc(user.uid);
      final existing = await docRef.get();
      if (!existing.exists) {
        await docRef.set({
          'uid': user.uid,
          'name': trimmedName,
          'email': user.email ?? trimmedEmail,
          'role': role.key,
          if (role == UserRole.student) 'studentId': trimmedAcademicId,
          if (role == UserRole.lecturer) 'lecturerId': trimmedAcademicId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      final appUser = AppUser(
        uid: user.uid,
        name: trimmedName,
        email: user.email ?? trimmedEmail,
        role: role,
        studentId: role == UserRole.student ? trimmedAcademicId : null,
        lecturerId: role == UserRole.lecturer ? trimmedAcademicId : null,
        createdAt: DateTime.now(),
      );
      _manualSessionController.add(appUser);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapAuthError(e.code), code: e.code);
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  @override
  Future<void> updateBiodata(BiodataUpdate biodata) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Sesi tidak valid. Silakan masuk kembali.');
    }

    try {
      final docRef = _users.doc(user.uid);
      final payload = <String, dynamic>{
        'name': biodata.name.trim(),
        'displayName': _nullableTrimmed(biodata.displayName),
        'birthPlace': _nullableTrimmed(biodata.birthPlace),
        'birthDate': biodata.birthDate != null
            ? Timestamp.fromDate(biodata.birthDate!)
            : null,
        'gender': biodata.gender,
        'phoneNumber': _nullableTrimmed(biodata.phoneNumber),
        'address': _nullableTrimmed(biodata.address),
        'studentId': _nullableTrimmed(biodata.studentId),
        'lecturerId': _nullableTrimmed(biodata.lecturerId),
        'faculty': _nullableTrimmed(biodata.faculty),
        'studyProgram': _nullableTrimmed(biodata.studyProgram),
        'entryYear': biodata.entryYear,
        'employeeId': _nullableTrimmed(biodata.employeeId),
        'position': _nullableTrimmed(biodata.position),
        'department': _nullableTrimmed(biodata.department),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await docRef.update(payload);
      final snapshot = await docRef.get();
      final data = snapshot.data();
      if (snapshot.exists && data != null) {
        _manualSessionController.add(_fromFirestore(snapshot.id, data));
      }
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  @override
  Future<void> updateProfilePhoto(String? photoBase64) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Sesi tidak valid. Silakan masuk kembali.');
    }
    try {
      final docRef = _users.doc(user.uid);
      await docRef.update({
        'photoBase64': (photoBase64 != null && photoBase64.isNotEmpty)
            ? photoBase64
            : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final snapshot = await docRef.get();
      final data = snapshot.data();
      if (snapshot.exists && data != null) {
        _manualSessionController.add(_fromFirestore(snapshot.id, data));
      }
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreError(e.code), code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    _manualSessionController.add(null);
  }

  String? _nullableTrimmed(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime? _parseTimestamp(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    return null;
  }

  AppUser _fromFirestore(String uid, Map<String, dynamic> data) {
    final roleRaw = data['role'] as String?;
    final role = UserRole.fromKey(roleRaw);
    final entryYearRaw = data['entryYear'];
    return AppUser(
      uid: uid,
      name: (data['name'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      role: role,
      displayName: data['displayName'] as String?,
      birthPlace: data['birthPlace'] as String?,
      birthDate: _parseTimestamp(data['birthDate']),
      gender: data['gender'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      address: data['address'] as String?,
      studentId: data['studentId'] as String?,
      lecturerId: data['lecturerId'] as String?,
      faculty: data['faculty'] as String?,
      studyProgram: data['studyProgram'] as String?,
      entryYear: entryYearRaw is num ? entryYearRaw.toInt() : null,
      employeeId: data['employeeId'] as String?,
      position: data['position'] as String?,
      department: data['department'] as String?,
      photoBase64: data['photoBase64'] as String?,
      photoUrl: data['photoUrl'] as String?,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Koneksi bermasalah. Coba lagi.';
      default:
        return 'Gagal memproses autentikasi. Coba lagi.';
    }
  }

  String _mapFirestoreError(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Akses ditolak oleh aturan keamanan server.';
      case 'unavailable':
        return 'Koneksi bermasalah. Coba lagi.';
      default:
        return 'Terjadi kesalahan saat mengakses profil akun.';
    }
  }
}
