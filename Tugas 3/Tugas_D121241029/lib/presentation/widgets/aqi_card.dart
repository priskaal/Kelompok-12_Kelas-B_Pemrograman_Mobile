import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/aqi_helper.dart';
import '../../data/models/air_quality_data.dart';
import 'aqi_gauge.dart';
import 'bento_block.dart';

/// Primary modular AQI summary card showing US AQI, category, station, and gauge.
class AqiCard extends StatelessWidget {
  const AqiCard({super.key, required this.data, required this.searchedCity});

  final AirQualityData data;
  final String searchedCity;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;
    final category = data.category;
    final formattedAqi = AqiHelper.formatValue(data.aqi);

    return BentoBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'US AQI (WAQI)',
                style: TextStyle(
                  color: colors.onBlockSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  category.label,
                  style: TextStyle(
                    color: category.onColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                formattedAqi,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: colors.onBlockPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (data.dominantPollutant != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.blockElevated,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Dominan: ${AqiHelper.pollutantDisplayName(data.dominantPollutant)}',
                    style: TextStyle(
                      color: colors.accentLavender,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AqiGauge(aqi: data.aqi, category: category),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.blockElevated,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sensors_rounded,
                      size: 18,
                      color: colors.accentLavender,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.stationName,
                            style: TextStyle(
                              color: colors.onBlockPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pencarian: "$searchedCity" • Data stasiun tidak selalu mewakili seluruh kota.',
                            style: TextStyle(
                              color: colors.onBlockSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: colors.onBlockSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data pengukuran terakhir yang tersedia: ${data.formattedMeasurementTime}',
                        style: TextStyle(
                          color: colors.onBlockSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
