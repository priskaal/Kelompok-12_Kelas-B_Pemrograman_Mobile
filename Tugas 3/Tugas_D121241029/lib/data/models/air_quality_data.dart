import '../../core/errors/app_exception.dart';
import '../../core/utils/aqi_helper.dart';

/// Attribution entry from WAQI `data.attributions`.
class DataAttribution {
  const DataAttribution({required this.name, this.url});

  final String name;
  final String? url;
}

/// Parsed air quality reading for a single WAQI monitoring station.
class AirQualityData {
  const AirQualityData({
    required this.aqi,
    required this.stationName,
    this.stationUrl,
    this.dominantPollutant,
    this.measurementTime,
    this.timezone,
    this.pollutantSubIndices = const {},
    this.attributions = const [],
  });

  final num aqi;
  final String stationName;
  final String? stationUrl;
  final String? dominantPollutant;
  final String? measurementTime;
  final String? timezone;
  final Map<String, num> pollutantSubIndices;
  final List<DataAttribution> attributions;

  AqiCategory get category => AqiHelper.classify(aqi);

  String get formattedMeasurementTime {
    final time = measurementTime?.trim();
    if (time == null || time.isEmpty) {
      return 'Waktu pengukuran tidak tersedia';
    }
    final tz = timezone?.trim();
    if (tz != null && tz.isNotEmpty) {
      return '$time ($tz)';
    }
    return time;
  }

  /// Parses WAQI `data` payload defensively; throws [AppException] on invalid data.
  factory AirQualityData.fromWaqiData(Map<String, dynamic> data) {
    final rawAqi = data['aqi'];
    if (rawAqi is! num || !rawAqi.isFinite || rawAqi < 0) {
      throw const AppException(
        'Nilai AQI dari stasiun tidak valid atau belum tersedia.',
        type: AppErrorType.invalidData,
      );
    }

    final cityRaw = data['city'];
    final cityMap = cityRaw is Map<String, dynamic>
        ? cityRaw
        : (cityRaw is Map ? Map<String, dynamic>.from(cityRaw) : null);
    final stationName = _nonEmptyString(cityMap?['name']);
    if (stationName == null) {
      throw const AppException(
        'Informasi stasiun pemantauan tidak tersedia.',
        type: AppErrorType.invalidData,
      );
    }

    final stationUrl = _nonEmptyString(cityMap?['url']);
    final dominantPollutant = _nonEmptyString(data['dominentpol']);

    final timeRaw = data['time'];
    final timeMap = timeRaw is Map<String, dynamic>
        ? timeRaw
        : (timeRaw is Map ? Map<String, dynamic>.from(timeRaw) : null);
    final measurementTime =
        _nonEmptyString(timeMap?['s']) ?? _nonEmptyString(timeMap?['iso']);
    final timezone = _nonEmptyString(timeMap?['tz']);

    final subIndices = <String, num>{};
    final iaqiRaw = data['iaqi'];
    if (iaqiRaw is Map) {
      for (final entry in iaqiRaw.entries) {
        final key = entry.key?.toString().trim().toLowerCase();
        final valueMap = entry.value;
        if (key == null || key.isEmpty || valueMap is! Map) continue;
        final rawSubValue = valueMap['v'];
        if (rawSubValue is num && rawSubValue.isFinite && rawSubValue >= 0) {
          subIndices[key] = rawSubValue;
        }
      }
    }

    final attributions = <DataAttribution>[];
    final rawAttributions = data['attributions'];
    if (rawAttributions is List) {
      for (final item in rawAttributions) {
        if (item is! Map) continue;
        final name = _nonEmptyString(item['name']);
        if (name == null) continue;
        attributions.add(
          DataAttribution(name: name, url: _nonEmptyString(item['url'])),
        );
      }
    }

    return AirQualityData(
      aqi: rawAqi,
      stationName: stationName,
      stationUrl: stationUrl,
      dominantPollutant: dominantPollutant,
      measurementTime: measurementTime,
      timezone: timezone,
      pollutantSubIndices: Map.unmodifiable(subIndices),
      attributions: List.unmodifiable(attributions),
    );
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
