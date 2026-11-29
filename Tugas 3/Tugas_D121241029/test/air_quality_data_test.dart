import 'package:flutter_test/flutter_test.dart';
import 'package:udaradisana/core/errors/app_exception.dart';
import 'package:udaradisana/core/utils/aqi_helper.dart';
import 'package:udaradisana/data/models/air_quality_data.dart';

void main() {
  group('AirQualityData.fromWaqiData', () {
    test('parses complete WAQI data payload accurately', () {
      final data = AirQualityData.fromWaqiData({
        'aqi': 78,
        'city': {
          'name': 'Jakarta Central, Indonesia',
          'url': 'https://aqicn.org/city/jakarta/',
        },
        'dominentpol': 'pm25',
        'time': {'s': '2026-11-29 09:00:00', 'tz': '+07:00'},
        'iaqi': {
          'pm25': {'v': 78},
          'pm10': {'v': 42},
        },
        'attributions': [
          {'name': 'BMKG Indonesia', 'url': 'https://bmkg.go.id/'},
        ],
      });

      expect(data.aqi, 78);
      expect(data.category, AqiCategory.moderate);
      expect(data.stationName, 'Jakarta Central, Indonesia');
      expect(data.stationUrl, 'https://aqicn.org/city/jakarta/');
      expect(data.dominantPollutant, 'pm25');
      expect(data.formattedMeasurementTime, '2026-11-29 09:00:00 (+07:00)');
      expect(data.pollutantSubIndices['pm25'], 78);
      expect(data.pollutantSubIndices['pm10'], 42);
      expect(data.attributions.single.name, 'BMKG Indonesia');
    });

    test('handles missing optional fields gracefully (T09)', () {
      final data = AirQualityData.fromWaqiData({
        'aqi': 42,
        'city': {'name': 'Bandung Station'},
      });

      expect(data.aqi, 42);
      expect(data.category, AqiCategory.good);
      expect(data.dominantPollutant, isNull);
      expect(data.formattedMeasurementTime, 'Waktu pengukuran tidak tersedia');
      expect(data.pollutantSubIndices, isEmpty);
      expect(data.attributions, isEmpty);
    });

    test('rejects invalid AQI values and missing station (T10)', () {
      expect(
        () => AirQualityData.fromWaqiData({
          'aqi': '-',
          'city': {'name': 'Jakarta'},
        }),
        throwsA(
          isA<AppException>().having(
            (e) => e.type,
            'type',
            AppErrorType.invalidData,
          ),
        ),
      );

      expect(
        () => AirQualityData.fromWaqiData({
          'aqi': -1,
          'city': {'name': 'Jakarta'},
        }),
        throwsA(isA<AppException>()),
      );

      expect(
        () => AirQualityData.fromWaqiData({
          'aqi': double.nan,
          'city': {'name': 'Jakarta'},
        }),
        throwsA(isA<AppException>()),
      );

      expect(
        () => AirQualityData.fromWaqiData({
          'aqi': 55,
          'city': {'name': '   '},
        }),
        throwsA(isA<AppException>()),
      );
    });
  });
}
