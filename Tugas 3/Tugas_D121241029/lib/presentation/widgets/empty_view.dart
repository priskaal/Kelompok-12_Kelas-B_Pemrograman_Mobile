import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'bento_block.dart';

/// Initial state when no city has been searched yet (`future == null`).
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.onCitySelected});

  final ValueChanged<String> onCitySelected;

  static const List<String> suggestedCities = [
    'Jakarta',
    'Surabaya',
    'Bandung',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return BentoBlock(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.accentLavender,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.air_rounded,
              color: colors.onAccentLavender,
              size: 28,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Bagaimana kualitas udara hari ini?',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: colors.onBlockPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Masukkan nama kota di atas untuk melihat indeks US AQI dari stasiun pemantauan terdekat yang tersedia di WAQI.',
            style: TextStyle(
              color: colors.onBlockSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'CONTOH KOTA',
            style: TextStyle(
              color: colors.onBlockSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestedCities.map((city) {
              return ActionChip(
                label: Text(
                  city,
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: colors.blockElevated,
                side: BorderSide(color: colors.segmentTrack),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                onPressed: () => onCitySelected(city),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            'Catatan: saran kota tidak menjamin ketersediaan data stasiun pada saat pencarian.',
            style: TextStyle(color: colors.onBlockSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
