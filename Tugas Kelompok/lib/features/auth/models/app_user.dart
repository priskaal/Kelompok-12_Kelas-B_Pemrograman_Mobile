/// Canonical user roles enforced across app routing and Firestore rules.
enum UserRole {
  student('student', 'Mahasiswa'),
  lecturer('lecturer', 'Dosen'),
  admin('admin', 'Admin');

  const UserRole(this.key, this.label);

  final String key;
  final String label;

  /// Parses [raw] strictly. Unknown or missing roles throw [FormatException]
  /// rather than defaulting permissively.
  static UserRole fromKey(String? raw) {
    for (final role in UserRole.values) {
      if (role.key == raw) return role;
    }
    throw FormatException('Peran pengguna tidak dikenal: $raw');
  }
}

/// Typed user profile stored in `users/{uid}` with backward-compatible nullable biodata fields.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.displayName,
    this.birthPlace,
    this.birthDate,
    this.gender,
    this.phoneNumber,
    this.address,
    this.studentId,
    this.lecturerId,
    this.faculty,
    this.studyProgram,
    this.entryYear,
    this.employeeId,
    this.position,
    this.department,
    this.photoBase64,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;

  // Personal biodata
  final String? displayName;
  final String? birthPlace;
  final DateTime? birthDate;
  final String? gender;
  final String? phoneNumber;
  final String? address;

  // Student academic info
  final String? studentId;
  // Lecturer identifier (NIP/NIDN)
  final String? lecturerId;
  final String? faculty;
  final String? studyProgram;
  final int? entryYear;

  // Admin/staff info
  final String? employeeId;
  final String? position;
  final String? department;

  // Profile photo
  final String? photoBase64;
  final String? photoUrl;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isStudent => role == UserRole.student;
  bool get isLecturer => role == UserRole.lecturer;
  bool get isReporter => role == UserRole.student || role == UserRole.lecturer;
  String? get academicIdentifier => switch (role) {
    UserRole.student => studentId,
    UserRole.lecturer => lecturerId ?? employeeId,
    UserRole.admin => employeeId,
  };
  String get academicIdentifierLabel => switch (role) {
    UserRole.student => 'NIM',
    UserRole.lecturer => 'NIP / NIDN',
    UserRole.admin => 'NIP',
  };
  bool get hasProfilePhoto =>
      (photoBase64 != null && photoBase64!.isNotEmpty) ||
      (photoUrl != null && photoUrl!.isNotEmpty);

  String get preferredName {
    final nick = displayName?.trim() ?? '';
    return nick.isNotEmpty ? nick : name;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppUser copyWith({
    String? name,
    String? displayName,
    String? birthPlace,
    DateTime? birthDate,
    String? gender,
    String? phoneNumber,
    String? address,
    String? studentId,
    String? lecturerId,
    String? faculty,
    String? studyProgram,
    int? entryYear,
    String? employeeId,
    String? position,
    String? department,
    String? photoBase64,
    bool clearPhoto = false,
    DateTime? updatedAt,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      role: role,
      displayName: displayName ?? this.displayName,
      birthPlace: birthPlace ?? this.birthPlace,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      studentId: studentId ?? this.studentId,
      lecturerId: lecturerId ?? this.lecturerId,
      faculty: faculty ?? this.faculty,
      studyProgram: studyProgram ?? this.studyProgram,
      entryYear: entryYear ?? this.entryYear,
      employeeId: employeeId ?? this.employeeId,
      position: position ?? this.position,
      department: department ?? this.department,
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      photoUrl: clearPhoto ? null : photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Payload for updating user biodata without touching uid, email, or role.
class BiodataUpdate {
  const BiodataUpdate({
    required this.name,
    this.displayName,
    this.birthPlace,
    this.birthDate,
    this.gender,
    this.phoneNumber,
    this.address,
    this.studentId,
    this.lecturerId,
    this.faculty,
    this.studyProgram,
    this.entryYear,
    this.employeeId,
    this.position,
    this.department,
  });

  final String name;
  final String? displayName;
  final String? birthPlace;
  final DateTime? birthDate;
  final String? gender;
  final String? phoneNumber;
  final String? address;
  final String? studentId;
  final String? lecturerId;
  final String? faculty;
  final String? studyProgram;
  final int? entryYear;
  final String? employeeId;
  final String? position;
  final String? department;
}
