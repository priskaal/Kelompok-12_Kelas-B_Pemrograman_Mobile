import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists light/dark theme preference across app restarts.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({ThemeMode initialMode = ThemeMode.light})
    : _themeMode = initialMode;

  static const String _prefKey = 'fixcampus_dark_mode';

  ThemeMode _themeMode;
  bool _disposed = false;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Loads saved theme preference from [SharedPreferences].
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool(_prefKey) ?? false;
      final loaded = isDark ? ThemeMode.dark : ThemeMode.light;
      if (!_disposed && loaded != _themeMode) {
        _themeMode = loaded;
        notifyListeners();
      }
    } catch (_) {
      // Ignore preference read errors in headless test environments.
    }
  }

  Future<void> toggleDarkMode(bool enabled) async {
    final next = enabled ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == next) return;
    _themeMode = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, enabled);
    } catch (_) {
      // Ignore storage write errors in headless test environments.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
