import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal key-value storage abstraction so [LocalStorageService] uses
/// [SharedPreferencesAsync] in production and can be faked cleanly in tests.
abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class _SharedPreferencesAsyncStore implements KeyValueStore {
  _SharedPreferencesAsyncStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Persists only non-sensitive user preferences (R03: SharedPreferencesAsync).
class LocalStorageService {
  LocalStorageService({KeyValueStore? store})
    : _store = store ?? _SharedPreferencesAsyncStore();

  static const String lastSearchedCityKey = 'last_searched_city';
  static const String themeModeKey = 'theme_mode';

  final KeyValueStore _store;

  /// Reads the last successfully searched city, returning null on read failure.
  Future<String?> getLastSearchedCity() async {
    try {
      final raw = await _store.getString(lastSearchedCityKey);
      final trimmed = raw?.trim();
      if (trimmed == null || trimmed.isEmpty) return null;
      return trimmed;
    } catch (_) {
      return null;
    }
  }

  /// Saves [city] after a valid API response. Returns false if write fails.
  Future<bool> saveLastSearchedCity(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return false;
    try {
      await _store.setString(lastSearchedCityKey, trimmed);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> clearLastSearchedCity() async {
    try {
      await _store.remove(lastSearchedCityKey);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<ThemeMode> getThemeMode() async {
    try {
      final raw = await _store.getString(themeModeKey);
      return switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<bool> saveThemeMode(ThemeMode mode) async {
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    try {
      await _store.setString(themeModeKey, serialized);
      return true;
    } catch (_) {
      return false;
    }
  }
}
