import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'bento_block.dart';

/// Loading state rendered while `FutureBuilder` awaits a fresh WAQI response.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.cityName});

  final String? cityName;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return Column(
      children: [
        BentoBlock(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3.2,
                  color: colors.accentLavender,
                  backgroundColor: colors.segmentTrack,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Memuat kualitas udara…',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onBlockPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (cityName != null && cityName!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Mengambil data terbaru untuk "${cityName!.trim()}"',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onBlockSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: BentoBlock(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBar(width: 64, color: colors.segmentTrack),
                    const SizedBox(height: 10),
                    _SkeletonBar(
                      width: 48,
                      height: 22,
                      color: colors.segmentTrack,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: BentoBlock(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBar(width: 64, color: colors.segmentTrack),
                    const SizedBox(height: 10),
                    _SkeletonBar(
                      width: 48,
                      height: 22,
                      color: colors.segmentTrack,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.color,
    this.height = 12,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
