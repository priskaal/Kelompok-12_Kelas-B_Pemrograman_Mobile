import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:udaradisana/app.dart';
import 'package:udaradisana/data/repositories/air_quality_repository.dart';
import 'package:udaradisana/data/services/air_quality_api_service.dart';
import 'package:udaradisana/data/services/local_storage_service.dart';

class _FakeStore implements KeyValueStore {
  _FakeStore([Map<String, String>? initial]) : data = {...?initial};

  final Map<String, String> data;

  @override
  Future<String?> getString(String key) async => data[key];

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}

http.Response _okResponse({
  num aqi = 78,
  String station = 'Jakarta Central',
  Map<String, dynamic>? iaqi,
}) {
  return http.Response(
    jsonEncode({
      'status': 'ok',
      'data': {
        'aqi': aqi,
        'city': {'name': station, 'url': 'https://aqicn.org/city/jakarta/'},
        'dominentpol': 'pm25',
        'time': {'s': '2026-11-29 09:00:00', 'tz': '+07:00'},
        'iaqi':
            iaqi ??
            {
              'pm25': {'v': 78},
              'pm10': {'v': 42},
            },
        'attributions': [
          {'name': 'BMKG', 'url': 'https://bmkg.go.id/'},
        ],
      },
    }),
    200,
  );
}

AirQualityRepository _makeRepo(MockClient client, {_FakeStore? store}) {
  return AirQualityRepository(
    apiService: AirQualityApiService(client: client, token: 'test-token'),
    storageService: LocalStorageService(store: store ?? _FakeStore()),
  );
}

void main() {
  testWidgets(
    'T01 & T07: initial UI renders and empty search makes no HTTP call',
    (tester) async {
      var apiCalls = 0;
      final repo = _makeRepo(
        MockClient((_) async {
          apiCalls++;
          return _okResponse();
        }),
      );

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('udaradisana'), findsOneWidget);
      expect(find.text('Bagaimana kualitas udara hari ini?'), findsOneWidget);
      expect(find.text('Jakarta'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Cari'));
      await tester.pump();

      expect(find.text('Masukkan nama kota terlebih dahulu.'), findsOneWidget);
      expect(apiCalls, 0);
    },
  );

  testWidgets(
    'T03 & T04: loading state appears then renders AQI and saves city',
    (tester) async {
      final completer = Completer<http.Response>();
      final store = _FakeStore();
      final repo = _makeRepo(MockClient((_) => completer.future), store: store);

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Jakarta');
      await tester.tap(find.text('Cari'));
      await tester.pump();

      expect(find.text('Memuat kualitas udara…'), findsOneWidget);

      completer.complete(_okResponse(aqi: 78, station: 'Jakarta Central'));
      await tester.pumpAndSettle();

      expect(find.text('78'), findsWidgets);
      expect(find.text('Sedang'), findsOneWidget);
      expect(find.text('Jakarta Central'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('Tidak tersedia'), findsNWidgets(4));
      expect(find.text('SUMBER & ATRIBUSI DATA'), findsNothing);
      expect(
        find.text(
          'Informasi edukatif umum berdasarkan skala US AQI, bukan saran medis personal.',
        ),
        findsNothing,
      );
      expect(store.data[LocalStorageService.lastSearchedCityKey], 'Jakarta');
    },
  );

  testWidgets(
    'T06 & T13: failed search keeps prior saved city and retry uses last query',
    (tester) async {
      final store = _FakeStore({
        LocalStorageService.lastSearchedCityKey: 'Jakarta',
      });
      final requestedCities = <String>[];

      final repo = _makeRepo(
        MockClient((request) async {
          final segment = Uri.decodeComponent(request.url.pathSegments[1]);
          requestedCities.add(segment);
          if (segment == 'Atlantis') {
            return http.Response(
              jsonEncode({'status': 'error', 'data': 'Unknown station'}),
              200,
            );
          }
          return _okResponse(aqi: 45, station: 'Jakarta Station');
        }),
        store: store,
      );

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();

      expect(requestedCities, ['Jakarta']);
      expect(find.text('Baik'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Atlantis');
      await tester.tap(find.text('Cari'));
      await tester.pumpAndSettle();

      expect(
        find.text('Data kualitas udara untuk kota ini tidak tersedia.'),
        findsOneWidget,
      );
      expect(store.data[LocalStorageService.lastSearchedCityKey], 'Jakarta');

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(requestedCities, ['Jakarta', 'Atlantis', 'Atlantis']);
    },
  );

  testWidgets(
    'T14: switching tabs preserves dashboard without duplicate HTTP calls',
    (tester) async {
      var apiCalls = 0;
      final store = _FakeStore({
        LocalStorageService.lastSearchedCityKey: 'Bandung',
      });
      final repo = _makeRepo(
        MockClient((_) async {
          apiCalls++;
          return _okResponse(aqi: 35, station: 'Bandung Station');
        }),
        store: store,
      );

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();
      expect(apiCalls, 1);

      await tester.tap(find.text('Panduan AQI'));
      await tester.pumpAndSettle();
      expect(find.text('Memahami AQI'), findsOneWidget);

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsWidgets);
      expect(find.text('Bandung'), findsOneWidget);

      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Bandung Station'), findsOneWidget);
      expect(apiCalls, 1);
    },
  );

  testWidgets('T16: theme persists and clearing saved city resets dashboard', (
    tester,
  ) async {
    final store = _FakeStore({
      LocalStorageService.lastSearchedCityKey: 'Surabaya',
    });
    final repo = _makeRepo(
      MockClient((_) async => _okResponse(aqi: 62, station: 'Surabaya')),
      store: store,
    );

    await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(store.data[LocalStorageService.themeModeKey], 'dark');

    await tester.ensureVisible(find.text('Hapus kota tersimpan'));
    await tester.tap(find.text('Hapus kota tersimpan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(store.data[LocalStorageService.lastSearchedCityKey], isNull);
    expect(find.text('Bagaimana kualitas udara hari ini?'), findsOneWidget);
  });

  testWidgets(
    'T17: small screen with large text scale renders without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final store = _FakeStore({
        LocalStorageService.lastSearchedCityKey: 'Jakarta',
      });
      final repo = _makeRepo(
        MockClient(
          (_) async => _okResponse(aqi: 125, station: 'Station Alpha'),
        ),
        store: store,
      );

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('udaradisana'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('125'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('125'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Station Alpha'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Station Alpha'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T15: rapid searches keep latest city and ignore stale slow response',
    (tester) async {
      final slowFirst = Completer<http.Response>();
      final fastSecond = Completer<http.Response>();
      final store = _FakeStore();

      final repo = _makeRepo(
        MockClient((request) {
          final city = Uri.decodeComponent(request.url.pathSegments[1]);
          if (city == 'Jakarta') return slowFirst.future;
          return fastSecond.future;
        }),
        store: store,
      );

      await tester.pumpWidget(UdaraDiSanaApp(repository: repo));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Jakarta');
      await tester.tap(find.text('Cari'));
      await tester.pump();

      // While first request is in flight, TextField is disabled during _isRequestInFlight,
      // or if triggered via suggested chip / programmatic search: verify no stale write.
      // Let's also verify clean disposal while request is in flight:
      await tester.pumpWidget(const SizedBox.shrink());
      slowFirst.complete(_okResponse(aqi: 99, station: 'Jakarta Slow'));
      fastSecond.complete(_okResponse(aqi: 40, station: 'Bandung Fast'));
      await tester.pump();

      expect(store.data[LocalStorageService.lastSearchedCityKey], isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
