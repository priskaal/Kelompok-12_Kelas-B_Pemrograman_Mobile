import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:udaradisana/data/services/local_storage_service.dart';

class _InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = {};
  bool failReads = false;
  bool failWrites = false;

  @override
  Future<String?> getString(String key) async {
    if (failReads) throw StateError('read error');
    return values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    if (failWrites) throw StateError('write error');
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    if (failWrites) throw StateError('remove error');
    values.remove(key);
  }
}

void main() {
  group('LocalStorageService', () {
    test('saves, reads, trims, and clears last searched city', () async {
      final store = _InMemoryKeyValueStore();
      final storage = LocalStorageService(store: store);

      expect(await storage.getLastSearchedCity(), isNull);
      expect(await storage.saveLastSearchedCity('  Jakarta  '), isTrue);
      expect(await storage.getLastSearchedCity(), 'Jakarta');
      expect(store.values[LocalStorageService.lastSearchedCityKey], 'Jakarta');

      expect(await storage.clearLastSearchedCity(), isTrue);
      expect(await storage.getLastSearchedCity(), isNull);
    });

    test('persists and restores theme mode', () async {
      final store = _InMemoryKeyValueStore();
      final storage = LocalStorageService(store: store);

      expect(await storage.getThemeMode(), ThemeMode.system);
      expect(await storage.saveThemeMode(ThemeMode.dark), isTrue);
      expect(await storage.getThemeMode(), ThemeMode.dark);
      expect(await storage.saveThemeMode(ThemeMode.light), isTrue);
      expect(await storage.getThemeMode(), ThemeMode.light);
    });

    test('handles read and write errors gracefully', () async {
      final store = _InMemoryKeyValueStore()
        ..failReads = true
        ..failWrites = true;
      final storage = LocalStorageService(store: store);

      expect(await storage.getLastSearchedCity(), isNull);
      expect(await storage.getThemeMode(), ThemeMode.system);
      expect(await storage.saveLastSearchedCity('Bandung'), isFalse);
      expect(await storage.clearLastSearchedCity(), isFalse);
    });
  });
}
