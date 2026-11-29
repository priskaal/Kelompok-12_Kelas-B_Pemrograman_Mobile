import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/aqi_helper.dart';

/// Segmented vertical-capsule 0–500 AQI meter inspired by the reference photo's
/// vertical bar progress indicator, with a marker for the active segment.
class AqiGauge extends StatelessWidget {
  const AqiGauge({super.key, required this.aqi, required this.category});

  final num aqi;
  final AqiCategory category;

  static const int _segmentCount = 20;
  static const double _maxScale = 500;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;
    final clamped = AqiHelper.clampForGauge(aqi);
    final ratio = clamped / _maxScale;
    final filledSegments = clamped == 0
        ? 0
        : (ratio * _segmentCount).ceil().clamp(1, _segmentCount);
    final markerIndex = filledSegments == 0 ? 0 : filledSegments - 1;

    return Semantics(
      label:
          'Indikator skala US AQI ${AqiHelper.formatValue(aqi)} dari 500, kategori ${category.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_segmentCount, (index) {
                final isFilled = index < filledSegments;
                final isMarker = index == markerIndex;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isMarker)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(bottom: 3),
                            decoration: BoxDecoration(
                              color: colors.accentLavender,
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          const SizedBox(height: 9),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? category.color
                                  : colors.segmentTrack,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScaleMark(label: '0', color: colors.onBlockSecondary),
              _ScaleMark(label: '100', color: colors.onBlockSecondary),
              _ScaleMark(label: '200', color: colors.onBlockSecondary),
              _ScaleMark(label: '300', color: colors.onBlockSecondary),
              _ScaleMark(label: '500+', color: colors.onBlockSecondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScaleMark extends StatelessWidget {
  const _ScaleMark({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
