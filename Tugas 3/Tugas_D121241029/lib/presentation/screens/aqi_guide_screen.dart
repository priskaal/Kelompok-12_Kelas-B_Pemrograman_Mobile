import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/aqi_helper.dart';
import '../widgets/bento_block.dart';

/// Explains the US AQI (WAQI) categories and the difference between AQI and concentration.
class AqiGuideScreen extends StatelessWidget {
  const AqiGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        children: [
          BentoBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PANDUAN SKALA',
                  style: TextStyle(
                    color: colors.accentLavender,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Memahami AQI',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: colors.onBlockPrimary),
                ),
                const SizedBox(height: 10),
                Text(
                  'Air Quality Index (AQI) adalah angka indeks standar untuk menggambarkan tingkat kualitas udara dari 0 hingga 500+. Semakin tinggi angkanya, semakin besar potensi risiko paparan polutan.',
                  style: TextStyle(
                    color: colors.onBlockSecondary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.blockElevated,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Indeks vs Konsentrasi: Nilai AQI dan subindeks (iaqi) adalah skor indeks, bukan konsentrasi fisik dalam µg/m³ atau ppm. Aplikasi ini memakai skala US AQI dari WAQI, bukan skala ISPU.',
                    style: TextStyle(
                      color: colors.onBlockPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (final category in AqiCategory.values) ...[
            BentoBlock(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: category.color,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          category.rangeLabel,
                          style: TextStyle(
                            color: category.onColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        category.label,
                        style: TextStyle(
                          color: colors.onBlockPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.advisory,
                    style: TextStyle(
                      color: colors.onBlockSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
