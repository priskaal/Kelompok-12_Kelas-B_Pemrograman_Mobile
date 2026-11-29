import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/aqi_helper.dart';
import 'bento_block.dart';

/// Responsive grid of pollutant subindex cards modeled after the photo's
/// paired metric tiles. Values from WAQI `iaqi` are labeled as AQI subindices.
class PollutantGrid extends StatelessWidget {
  const PollutantGrid({super.key, required this.subIndices});

  final Map<String, num> subIndices;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useSingleColumn = constraints.maxWidth < 330 || textScale > 1.3;
        final items = AqiHelper.trackedPollutants;

        if (useSingleColumn) {
          return Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                PollutantCard(info: items[i], value: subIndices[items[i].key]),
                if (i < items.length - 1) const SizedBox(height: 6),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < items.length; i += 2) {
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: PollutantCard(
                      info: items[i],
                      value: subIndices[items[i].key],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: i + 1 < items.length
                        ? PollutantCard(
                            info: items[i + 1],
                            value: subIndices[items[i + 1].key],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
          if (i + 2 < items.length) {
            rows.add(const SizedBox(height: 6));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

/// Single pollutant subindex tile (`Subindeks AQI`, never physical concentration).
class PollutantCard extends StatelessWidget {
  const PollutantCard({super.key, required this.info, required this.value});

  final PollutantInfo info;
  final num? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;
    final hasValue = value != null;
    final displayValue = hasValue ? AqiHelper.formatValue(value!) : '—';

    return BentoBlock(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.label,
                style: TextStyle(
                  color: colors.onBlockPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Subindeks AQI • ${info.fullName}',
                style: TextStyle(color: colors.onBlockSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            hasValue ? displayValue : '—',
            style: TextStyle(
              color: hasValue ? colors.onBlockPrimary : colors.onBlockSecondary,
              fontSize: 28,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (!hasValue)
            Text(
              'Tidak tersedia',
              style: TextStyle(color: colors.onBlockSecondary, fontSize: 11),
            ),
        ],
      ),
    );
  }
}
