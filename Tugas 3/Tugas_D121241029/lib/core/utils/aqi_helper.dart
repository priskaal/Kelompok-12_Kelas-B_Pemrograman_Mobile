import 'package:flutter/material.dart';

/// US AQI categories published by WAQI (0–500+ scale).
enum AqiCategory {
  good(
    rangeLabel: '0–50',
    label: 'Baik',
    color: Color(0xFF009966),
    advisory: 'Aktivitas luar ruangan umumnya dapat dilakukan seperti biasa.',
    useDarkOnColor: false,
  ),
  moderate(
    rangeLabel: '51–100',
    label: 'Sedang',
    color: Color(0xFFEAB308),
    advisory: 'Kelompok sangat sensitif perlu memperhatikan gejala dan menyesuaikan aktivitas.',
    useDarkOnColor: true,
  ),
  unhealthyForSensitive(
    rangeLabel: '101–150',
    label: 'Tidak sehat bagi kelompok sensitif',
    color: Color(0xFFF97316),
    advisory: 'Kelompok sensitif sebaiknya mengurangi aktivitas berat berkepanjangan di luar.',
    useDarkOnColor: true,
  ),
  unhealthy(
    rangeLabel: '151–200',
    label: 'Tidak sehat',
    color: Color(0xFFDC2626),
    advisory:
        'Kurangi aktivitas berat di luar ruangan, terutama kelompok sensitif.',
    useDarkOnColor: false,
  ),
  veryUnhealthy(
    rangeLabel: '201–300',
    label: 'Sangat tidak sehat',
    color: Color(0xFF9333EA),
    advisory: 'Hindari aktivitas berat di luar ruangan dan kurangi paparan.',
    useDarkOnColor: false,
  ),
  hazardous(
    rangeLabel: '>300',
    label: 'Berbahaya',
    color: Color(0xFF881337),
    advisory: 'Hindari aktivitas luar yang tidak perlu dan ikuti anjuran otoritas setempat.',
    useDarkOnColor: false,
  );

  const AqiCategory({
    required this.rangeLabel,
    required this.label,
    required this.color,
    required this.advisory,
    required this.useDarkOnColor,
  });

  final String rangeLabel;
  final String label;
  final Color color;
  final String advisory;
  final bool useDarkOnColor;

  Color get onColor =>
      useDarkOnColor ? const Color(0xFF081C1F) : const Color(0xFFFFFFFF);
}

/// Pollutant metadata ordered consistently on the dashboard.
class PollutantInfo {
  const PollutantInfo({
    required this.key,
    required this.label,
    required this.fullName,
  });

  final String key;
  final String label;
  final String fullName;
}

/// Helper for US AQI classification, formatting, and pollutant metadata.
class AqiHelper {
  AqiHelper._();

  static const List<PollutantInfo> trackedPollutants = [
    PollutantInfo(key: 'pm25', label: 'PM2.5', fullName: 'Partikulat Halus'),
    PollutantInfo(key: 'pm10', label: 'PM10', fullName: 'Partikulat Kasar'),
    PollutantInfo(key: 'o3', label: 'O3', fullName: 'Ozon Permukaan'),
    PollutantInfo(key: 'no2', label: 'NO2', fullName: 'Nitrogen Dioksida'),
    PollutantInfo(key: 'so2', label: 'SO2', fullName: 'Sulfur Dioksida'),
    PollutantInfo(key: 'co', label: 'CO', fullName: 'Karbon Monoksida'),
  ];

  /// Classifies a non-negative US AQI value using inclusive upper bounds.
  static AqiCategory classify(num aqi) {
    if (aqi <= 50) return AqiCategory.good;
    if (aqi <= 100) return AqiCategory.moderate;
    if (aqi <= 150) return AqiCategory.unhealthyForSensitive;
    if (aqi <= 200) return AqiCategory.unhealthy;
    if (aqi <= 300) return AqiCategory.veryUnhealthy;
    return AqiCategory.hazardous;
  }

  /// Formats AQI without rounding across category boundaries.
  static String formatValue(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  /// Clamps only visual gauge representation; reported AQI > 500 stays intact.
  static double clampForGauge(num aqi) => aqi.clamp(0, 500).toDouble();

  static String pollutantDisplayName(String? rawKey) {
    if (rawKey == null || rawKey.trim().isEmpty) {
      return 'Tidak tersedia';
    }
    final normalized = rawKey.trim().toLowerCase();
    for (final info in trackedPollutants) {
      if (info.key == normalized) {
        return info.label;
      }
    }
    return rawKey.trim().toUpperCase();
  }
}
