import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/aqi_helper.dart';
import 'bento_block.dart';

/// Educational activity advisory card modeled after the photo's achievement block.
class HealthAdviceCard extends StatelessWidget {
  const HealthAdviceCard({super.key, required this.category});

  final AqiCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return BentoBlock(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.accentLavender,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.directions_walk_rounded,
              color: colors.onAccentLavender,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panduan Aktivitas (${category.label})',
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.advisory,
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
