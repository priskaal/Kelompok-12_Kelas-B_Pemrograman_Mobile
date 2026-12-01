import '../models/app_user.dart';

/// Authentication exception with user-friendly Indonesian message.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Contract for authentication and user profile session management (Owner: Member 1).
abstract class AuthRepository {
  /// Emits the authenticated [AppUser] when signed in and profile is loaded,
  /// or `null` when signed out.
  Stream<AppUser?> watchSession();

  Future<void> signIn({required String email, required String password});

  /// Registers a new student or lecturer account. Never allows [UserRole.admin].
  Future<void> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.student,
    String? academicId,
  });

  Future<void> updateBiodata(BiodataUpdate biodata);

  /// Updates or removes (`null`) the user's profile photo.
  Future<void> updateProfilePhoto(String? photoBase64);

  Future<void> signOut();
}
