import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';

/// Compact map preview card with address, coordinates, and "Buka di Google Maps" launcher.
class ReportMapPreview extends StatelessWidget {
  const ReportMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.googleMapsUrl,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String googleMapsUrl;
  final String? address;

  /// Test hook to intercept external map launches in widget tests.
  @visibleForTesting
  static Future<bool> Function(Uri uri)? debugUrlLauncher;

  /// Optional test flag to disable remote OpenStreetMap tile requests during tests.
  @visibleForTesting
  static bool disableMapTiles = false;

  Future<void> _openGoogleMaps(BuildContext context) async {
    final uri = Uri.parse(googleMapsUrl);
    try {
      final launched = debugUrlLauncher != null
          ? await debugUrlLauncher!(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi Google Maps.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kendala saat membuka Google Maps.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final point = LatLng(latitude, longitude);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('Titik Lokasi Peta', style: textTheme.titleLarge),
                const Spacer(),
                Text(
                  '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (address != null && address!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                address!,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              child: Container(
                height: 150,
                color: colorScheme.surfaceContainerHighest,
                child: IgnorePointer(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: point,
                      initialZoom: 16.5,
                    ),
                    children: [
                      if (!ReportMapPreview.disableMapTiles)
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.fixcampus.fixcampus',
                        ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: point,
                            width: 36,
                            height: 36,
                            child: const Icon(
                              Icons.location_pin,
                              color: AppColors.primary,
                              size: 36,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _openGoogleMaps(context),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Buka di Google Maps'),
            ),
          ],
        ),
      ),
    );
  }
}
