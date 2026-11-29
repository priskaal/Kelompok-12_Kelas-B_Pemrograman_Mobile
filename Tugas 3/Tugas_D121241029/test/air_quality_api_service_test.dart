import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:udaradisana/core/errors/app_exception.dart';
import 'package:udaradisana/data/services/air_quality_api_service.dart';

void main() {
  group('AirQualityApiService', () {
    test(
      'rejects empty city or missing token without making HTTP call',
      () async {
        var calls = 0;
        final client = MockClient((_) async {
          calls++;
          return http.Response('{}', 200);
        });

        final noTokenService = AirQualityApiService(client: client, token: '');
        await expectLater(
          noTokenService.fetchCityAirQuality('Jakarta'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.missingToken,
            ),
          ),
        );

        final validTokenService = AirQualityApiService(
          client: client,
          token: 'test-token',
        );
        await expectLater(
          validTokenService.fetchCityAirQuality('   '),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.validation,
            ),
          ),
        );
        expect(calls, 0);
      },
    );

    test('URL-encodes city and parses successful response', () async {
      Uri? capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'data': {
              'aqi': 85,
              'city': {'name': 'Bandung Barat'},
              'dominentpol': 'pm25',
            },
          }),
          200,
        );
      });

      final service = AirQualityApiService(
        client: client,
        token: 'secret-token-value',
      );
      final result = await service.fetchCityAirQuality('Bandung Barat');

      expect(capturedUri?.path, '/feed/Bandung%20Barat/');
      expect(capturedUri?.queryParameters['token'], 'secret-token-value');
      expect(result.aqi, 85);
      expect(result.stationName, 'Bandung Barat');
    });

    test(
      'maps socket failure, timeout, 429, and malformed JSON safely',
      () async {
        final offlineService = AirQualityApiService(
          client: MockClient(
            (_) async => throw const SocketException('offline'),
          ),
          token: 'secret-token-value',
        );
        await expectLater(
          offlineService.fetchCityAirQuality('Jakarta'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.network,
            ),
          ),
        );

        final timeoutService = AirQualityApiService(
          client: MockClient((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            return http.Response('{}', 200);
          }),
          token: 'secret-token-value',
          timeout: const Duration(milliseconds: 10),
        );
        await expectLater(
          timeoutService.fetchCityAirQuality('Jakarta'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.timeout,
            ),
          ),
        );

        final rateLimitedService = AirQualityApiService(
          client: MockClient((_) async => http.Response('rate limit', 429)),
          token: 'secret-token-value',
        );
        await expectLater(
          rateLimitedService.fetchCityAirQuality('Jakarta'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.rateLimited,
            ),
          ),
        );

        final badJsonService = AirQualityApiService(
          client: MockClient((_) async => http.Response('not-json', 200)),
          token: 'secret-token-value',
        );
        try {
          await badJsonService.fetchCityAirQuality('Jakarta');
          fail('Expected AppException');
        } on AppException catch (e) {
          expect(e.type, AppErrorType.invalidData);
          expect(e.message.contains('secret-token-value'), isFalse);
        }
      },
    );

    test(
      'differentiates unknown station vs other provider status errors',
      () async {
        final notFoundService = AirQualityApiService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({'status': 'error', 'data': 'Unknown station'}),
              200,
            ),
          ),
          token: 'tok',
        );
        await expectLater(
          notFoundService.fetchCityAirQuality('Atlantis'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.cityNotFound,
            ),
          ),
        );

        final genericErrorService = AirQualityApiService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'status': 'error',
                'data': 'Internal upstream error',
              }),
              200,
            ),
          ),
          token: 'tok',
        );
        await expectLater(
          genericErrorService.fetchCityAirQuality('Jakarta'),
          throwsA(
            isA<AppException>().having(
              (e) => e.type,
              'type',
              AppErrorType.serviceUnavailable,
            ),
          ),
        );
      },
    );
  });
}
