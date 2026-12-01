import 'dart:async';

import '../models/app_user.dart';
import 'auth_repository.dart';

/// In-memory development mock implementation of [AuthRepository].
class MockAuthRepository implements AuthRepository {
  MockAuthRepository() {
    _controller = StreamController<AppUser?>.broadcast();
  }

  late final StreamController<AppUser?> _controller;
  AppUser? _currentUser;

  final Map<String, _MockAccount> _accounts = {
    'student@fixcampus.test': _MockAccount(
      password: r'Demo123!',
      user: AppUser(
        uid: 'mock-student-1',
        name: 'Andi Pratama',
        displayName: 'Andi',
        email: 'student@fixcampus.test',
        role: UserRole.student,
        studentId: '220101001',
        faculty: 'Teknik',
        studyProgram: 'Informatika',
        entryYear: 2022,
        createdAt: DateTime(2026, 11, 20, 9, 0),
      ),
    ),
    'student2@fixcampus.test': _MockAccount(
      password: r'Demo123!',
      user: AppUser(
        uid: 'mock-student-2',
        name: 'Siti Rahma',
        email: 'student2@fixcampus.test',
        role: UserRole.student,
        studentId: 'D121221045',
        createdAt: DateTime(2026, 11, 21, 10, 30),
      ),
    ),
    'dosen@fixcampus.test': _MockAccount(
      password: r'Demo123!',
      user: AppUser(
        uid: 'mock-lecturer-1',
        name: 'Dr. Budi Santoso',
        displayName: 'Pak Budi',
        email: 'dosen@fixcampus.test',
        role: UserRole.lecturer,
        lecturerId: '198508152010121001',
        faculty: 'Teknik',
        department: 'Teknik Informatika',
        createdAt: DateTime(2026, 11, 19, 9, 0),
      ),
    ),
    'admin@fixcampus.test': _MockAccount(
      password: r'Demo123!',
      user: AppUser(
        uid: 'mock-admin-1',
        name: 'Admin Fasilitas',
        displayName: 'Admin',
        email: 'admin@fixcampus.test',
        role: UserRole.admin,
        position: 'Koordinator Sarpras',
        department: 'Biro Sarana & Prasarana',
        createdAt: DateTime(2026, 11, 18, 8, 0),
      ),
    ),
  };

  @override
  Stream<AppUser?> watchSession() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = email.trim().toLowerCase();
    final account = _accounts[normalized];
    if (account == null || account.password != password) {
      throw const AuthFailure('Email atau kata sandi tidak sesuai.');
    }
    _currentUser = account.user;
    _controller.add(_currentUser);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.student,
    String? academicId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (role == UserRole.admin) {
      throw const AuthFailure(
        'Registrasi publik hanya tersedia untuk Mahasiswa dan Dosen.',
      );
    }
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      throw const AuthFailure('Email sudah terdaftar.');
    }
    final trimmedId = academicId?.trim() ?? '';
    if (trimmedId.isEmpty) {
      throw AuthFailure(
        role == UserRole.lecturer
            ? 'NIP/NIDN wajib diisi.'
            : 'NIM wajib diisi.',
      );
    }
    final newUser = AppUser(
      uid: 'mock-${role.key}-${_accounts.length + 1}',
      name: name.trim(),
      email: normalized,
      role: role,
      studentId: role == UserRole.student ? trimmedId : null,
      lecturerId: role == UserRole.lecturer ? trimmedId : null,
      createdAt: DateTime.now(),
    );
    _accounts[normalized] = _MockAccount(password: password, user: newUser);
    _currentUser = newUser;
    _controller.add(_currentUser);
  }

  @override
  Future<void> updateBiodata(BiodataUpdate biodata) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final current = _currentUser;
    if (current == null) {
      throw const AuthFailure('Sesi tidak valid. Silakan masuk kembali.');
    }
    final updated = AppUser(
      uid: current.uid,
      name: biodata.name.trim(),
      email: current.email,
      role: current.role,
      displayName: biodata.displayName?.trim(),
      birthPlace: biodata.birthPlace?.trim(),
      birthDate: biodata.birthDate,
      gender: biodata.gender,
      phoneNumber: biodata.phoneNumber?.trim(),
      address: biodata.address?.trim(),
      studentId: current.isStudent ? biodata.studentId?.trim() : null,
      lecturerId: current.isLecturer ? biodata.lecturerId?.trim() : null,
      faculty: current.isReporter ? biodata.faculty?.trim() : null,
      studyProgram: current.isStudent ? biodata.studyProgram?.trim() : null,
      entryYear: current.isStudent ? biodata.entryYear : null,
      employeeId: current.isAdmin ? biodata.employeeId?.trim() : null,
      position: current.isAdmin ? biodata.position?.trim() : null,
      department: !current.isStudent ? biodata.department?.trim() : null,
      photoBase64: current.photoBase64,
      photoUrl: current.photoUrl,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    _saveAccount(updated);
  }

  @override
  Future<void> updateProfilePhoto(String? photoBase64) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final current = _currentUser;
    if (current == null) {
      throw const AuthFailure('Sesi tidak valid. Silakan masuk kembali.');
    }
    final updated = current.copyWith(
      photoBase64: photoBase64,
      clearPhoto: photoBase64 == null || photoBase64.isEmpty,
      updatedAt: DateTime.now(),
    );
    _saveAccount(updated);
  }

  void _saveAccount(AppUser updated) {
    final existing = _accounts[updated.email];
    if (existing != null) {
      _accounts[updated.email] = _MockAccount(
        password: existing.password,
        user: updated,
      );
    }
    _currentUser = updated;
    _controller.add(_currentUser);
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

class _MockAccount {
  const _MockAccount({required this.password, required this.user});

  final String password;
  final AppUser user;
}
