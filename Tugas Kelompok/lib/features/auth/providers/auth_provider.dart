import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../models/app_user.dart';

enum AuthStatus { initializing, signedOut, authenticated, error }

/// Session and role state holder (Owner: Member 1).
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthRepository repository})
    : _repository = repository {
    _subscription = _repository.watchSession().listen(
      (user) {
        if (_disposed) return;
        _user = user;
        _status = user == null
            ? AuthStatus.signedOut
            : AuthStatus.authenticated;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        if (_disposed) return;
        _user = null;
        _status = AuthStatus.error;
        _errorMessage = error is AuthFailure
            ? error.message
            : 'Gagal memuat sesi pengguna.';
        notifyListeners();
      },
    );
  }

  final AuthRepository _repository;
  StreamSubscription<AppUser?>? _subscription;

  AuthStatus _status = AuthStatus.initializing;
  AppUser? _user;
  bool _isBusy = false;
  String? _errorMessage;
  bool _disposed = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (_isBusy) return false;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.signIn(email: email, password: password);
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return false;
    } finally {
      _isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.student,
    String? academicId,
  }) async {
    if (_isBusy) return false;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        academicId: academicId,
      );
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return false;
    } finally {
      _isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> updateBiodata(BiodataUpdate biodata) async {
    if (_isBusy) return false;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.updateBiodata(biodata);
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return false;
    } finally {
      _isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> updateProfilePhoto(String? photoBase64) async {
    if (_isBusy) return false;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.updateProfilePhoto(photoBase64);
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return false;
    } finally {
      _isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_isBusy) return;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.signOut();
    } finally {
      _isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
