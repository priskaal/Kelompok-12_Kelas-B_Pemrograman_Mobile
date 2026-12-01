import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:fixcampus/core/constants/app_colors.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/utils/validators.dart';

/// Selected map coordinate pair and optional human-readable reverse-geocoded address.
typedef SelectedLocationResult = ({
  double latitude,
  double longitude,
  String? address,
});

/// "Lokasi Laporan" form section combining building/room text input,
/// GPS geolocation ("Gunakan Lokasi Saya"), interactive map picker
/// ("Pilih Lokasi pada Peta" with tap + draggable pin), and reverse geocoding.
class LocationPickerSection extends StatefulWidget {
  const LocationPickerSection({
    super.key,
    required this.locationController,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.onLocationChanged,
    this.enabled = true,
  });

  final TextEditingController locationController;
  final double? latitude;
  final double? longitude;
  final String? address;
  final ValueChanged<SelectedLocationResult?> onLocationChanged;
  final bool enabled;

  /// Optional test hook to return coordinates without calling device GPS channels.
  @visibleForTesting
  static Future<({double latitude, double longitude})?> Function()?
  debugLocationFetcher;

  /// Optional test hook to reverse-geocode coordinates without native channels.
  @visibleForTesting
  static Future<String?> Function(double latitude, double longitude)?
  debugReverseGeocoder;

  /// Optional test flag to disable remote OpenStreetMap tile requests during tests.
  @visibleForTesting
  static bool disableMapTiles = false;

  static const LatLng unhasTamalanreaCenter = LatLng(-5.1319, 119.4883);
  static const LatLng unhasGowaCenter = LatLng(-5.2308, 119.5015);

  /// Resolves a readable Indonesian address from [latitude] and [longitude],
  /// returning `null` gracefully when offline or geocoding service is unavailable.
  static Future<String?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    if (debugReverseGeocoder != null) {
      return debugReverseGeocoder!(latitude, longitude);
    }
    if (kIsWeb) return null;
    try {
      final geocoder = Geocoding(locale: const Locale('id', 'ID'));
      final available = await geocoder.isPresent();
      if (!available) return null;
      final placemarks = await geocoder
          .placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 6));
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;
      final rawParts = [
        p.street,
        p.subLocality,
        p.locality,
        p.subAdministrativeArea,
        p.administrativeArea,
      ];
      final unique = <String>[];
      for (final part in rawParts) {
        final trimmed = part?.trim() ?? '';
        if (trimmed.isNotEmpty &&
            trimmed.toLowerCase() != 'unnamed road' &&
            !unique.any((e) => e.toLowerCase() == trimmed.toLowerCase())) {
          unique.add(trimmed);
        }
      }
      if (unique.isEmpty) return null;
      return unique.join(', ');
    } catch (_) {
      return null;
    }
  }

  @override
  State<LocationPickerSection> createState() => _LocationPickerSectionState();
}

class _LocationPickerSectionState extends State<LocationPickerSection> {
  bool _isLocating = false;
  bool _isResolvingAddress = false;
  String? _locationNotice;
  bool _showOpenSettingsAction = false;

  Future<void> _applyCoordinates(
    double lat,
    double lng, {
    String? knownAddress,
  }) async {
    widget.onLocationChanged((
      latitude: lat,
      longitude: lng,
      address: knownAddress,
    ));
    if (knownAddress != null) return;

    setState(() => _isResolvingAddress = true);
    try {
      final resolved = await LocationPickerSection.reverseGeocode(lat, lng);
      if (!mounted) return;
      if (widget.latitude == lat && widget.longitude == lng) {
        widget.onLocationChanged((
          latitude: lat,
          longitude: lng,
          address: resolved,
        ));
        if (resolved == null) {
          setState(() {
            _locationNotice = 'Koordinat tersimpan, namun alamat otomatis belum tersedia (periksa koneksi internet).';
          });
        }
      }
    } finally {
      if (mounted) setState(() => _isResolvingAddress = false);
    }
  }

  Future<({double latitude, double longitude})?> _fetchDevicePosition() async {
    if (LocationPickerSection.debugLocationFetcher != null) {
      return LocationPickerSection.debugLocationFetcher!();
    }
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _locationNotice = 'Layanan lokasi (GPS) nonaktif. Aktifkan GPS atau pilih lokasi pada peta.';
        });
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      if (mounted) {
        setState(() {
          _locationNotice = 'Izin lokasi ditolak. Anda tetap dapat memilih titik pada peta atau mengisi lokasi secara manual.';
        });
      }
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _locationNotice = 'Izin lokasi diblokir permanen. Buka Pengaturan untuk mengizinkan akses lokasi.';
          _showOpenSettingsAction = true;
        });
      }
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );
    return (latitude: position.latitude, longitude: position.longitude);
  }

  Future<void> _useMyLocation() async {
    if (_isLocating || !widget.enabled) return;

    setState(() {
      _isLocating = true;
      _locationNotice = null;
      _showOpenSettingsAction = false;
    });

    try {
      final coords = await _fetchDevicePosition();
      if (!mounted) return;
      if (coords == null) {
        if (LocationPickerSection.debugLocationFetcher != null) {
          setState(() {
            _locationNotice = 'Izin lokasi ditolak. Anda tetap bisa memilih lokasi pada peta atau mengisi keterangan secara manual.';
          });
        }
        return;
      }
      await _applyCoordinates(coords.latitude, coords.longitude);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationNotice = 'Gagal mendeteksi lokasi GPS saat ini. Coba lagi atau pilih lokasi pada peta.';
      });
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _openMapPicker() async {
    if (!widget.enabled) return;
    final initial = (widget.latitude != null && widget.longitude != null)
        ? LatLng(widget.latitude!, widget.longitude!)
        : LocationPickerSection.unhasTamalanreaCenter;

    final picked = await showModalBottomSheet<SelectedLocationResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => _MapCoordinatePickerSheet(
        initialPoint: initial,
        initialAddress: widget.address,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _locationNotice = null;
        _showOpenSettingsAction = false;
      });
      await _applyCoordinates(
        picked.latitude,
        picked.longitude,
        knownAddress: picked.address,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final hasCoords = widget.latitude != null && widget.longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Lokasi Laporan', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: widget.locationController,
          maxLength: 120,
          enabled: widget.enabled,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Lokasi *',
            hintText: 'Contoh: Gedung Fakultas Teknik, Ruang 201',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          validator: Validators.reportLocation,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            OutlinedButton.icon(
              onPressed: widget.enabled ? _openMapPicker : null,
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('Pilih Lokasi pada Peta'),
            ),
            OutlinedButton.icon(
              onPressed: (!widget.enabled || _isLocating)
                  ? null
                  : _useMyLocation,
              icon: _isLocating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 18),
              label: Text(
                _isLocating ? 'Mencari lokasi...' : 'Gunakan Lokasi Saya',
              ),
            ),
          ],
        ),
        if (_locationNotice != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _locationNotice!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                if (_showOpenSettingsAction) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  TextButton(
                    onPressed: Geolocator.openAppSettings,
                    child: const Text('Buka Pengaturan'),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (hasCoords) ...[
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 130,
                  child: IgnorePointer(
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(
                          widget.latitude!,
                          widget.longitude!,
                        ),
                        initialZoom: 16.5,
                      ),
                      children: [
                        if (!LocationPickerSection.disableMapTiles)
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.fixcampus.fixcampus',
                          ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(
                                widget.latitude!,
                                widget.longitude!,
                              ),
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
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.pin_drop_outlined,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: _isResolvingAddress
                                ? Text(
                                    'Mengambil alamat lokasi...',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  )
                                : Text(
                                    (widget.address?.isNotEmpty == true)
                                        ? widget.address!
                                        : 'Titik lokasi dipilih pada peta',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                          ),
                          IconButton(
                            tooltip: 'Hapus titik peta',
                            visualDensity: VisualDensity.compact,
                            onPressed: widget.enabled
                                ? () => widget.onLocationChanged(null)
                                : null,
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Latitude: ${widget.latitude!.toStringAsFixed(6)}  •  Longitude: ${widget.longitude!.toStringAsFixed(6)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MapCoordinatePickerSheet extends StatefulWidget {
  const _MapCoordinatePickerSheet({
    required this.initialPoint,
    this.initialAddress,
  });

  final LatLng initialPoint;
  final String? initialAddress;

  @override
  State<_MapCoordinatePickerSheet> createState() =>
      _MapCoordinatePickerSheetState();
}

class _MapCoordinatePickerSheetState extends State<_MapCoordinatePickerSheet> {
  final MapController _mapController = MapController();
  late LatLng _selected;
  String? _address;
  bool _isResolvingAddress = false;
  bool _isLocating = false;
  String? _sheetError;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPoint;
    _address = widget.initialAddress;
    if (_address == null) {
      _resolveAddress(_selected);
    }
  }

  Future<void> _resolveAddress(LatLng point) async {
    setState(() => _isResolvingAddress = true);
    try {
      final resolved = await LocationPickerSection.reverseGeocode(
        point.latitude,
        point.longitude,
      );
      if (!mounted) return;
      if (_selected == point) {
        setState(() => _address = resolved);
      }
    } finally {
      if (mounted) setState(() => _isResolvingAddress = false);
    }
  }

  void _selectPoint(LatLng target, {bool recenter = false}) {
    setState(() {
      _selected = target;
      _address = null;
      _sheetError = null;
    });
    if (recenter) {
      _mapController.move(target, _mapController.camera.zoom);
    }
    _resolveAddress(target);
  }

  Future<void> _useCurrentGpsInSheet() async {
    if (_isLocating) return;
    setState(() {
      _isLocating = true;
      _sheetError = null;
    });
    try {
      ({double latitude, double longitude})? coords;
      if (LocationPickerSection.debugLocationFetcher != null) {
        coords = await LocationPickerSection.debugLocationFetcher!();
      } else {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          if (mounted) {
            setState(
              () => _sheetError = 'GPS nonaktif. Aktifkan layanan lokasi.',
            );
          }
          return;
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          if (mounted) {
            setState(
              () => _sheetError = 'Izin lokasi ditolak. Ketuk peta atau geser pin secara manual.',
            );
          }
          return;
        }
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
        coords = (latitude: pos.latitude, longitude: pos.longitude);
      }
      if (!mounted || coords == null) return;
      _selectPoint(LatLng(coords.latitude, coords.longitude), recenter: true);
    } catch (_) {
      if (mounted) {
        setState(
          () => _sheetError = 'Gagal mengambil posisi GPS. Coba geser pin.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pilih Lokasi pada Peta', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Ketuk area peta atau geser pin merah untuk menyesuaikan titik lokasi.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  avatar: _isLocating
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 16),
                  label: const Text('Gunakan Lokasi Saya'),
                  onPressed: _isLocating ? null : _useCurrentGpsInSheet,
                ),
                const SizedBox(width: AppSpacing.xs),
                ActionChip(
                  avatar: const Icon(Icons.school_outlined, size: 16),
                  label: const Text('Unhas Tamalanrea'),
                  onPressed: () => _selectPoint(
                    LocationPickerSection.unhasTamalanreaCenter,
                    recenter: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                ActionChip(
                  avatar: const Icon(Icons.engineering_outlined, size: 16),
                  label: const Text('Unhas Teknik Gowa'),
                  onPressed: () => _selectPoint(
                    LocationPickerSection.unhasGowaCenter,
                    recenter: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 270,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selected,
                      initialZoom: 16.5,
                      onTap: (_, point) => _selectPoint(point),
                    ),
                    children: [
                      if (!LocationPickerSection.disableMapTiles)
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.fixcampus.fixcampus',
                        ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _selected,
                            width: 44,
                            height: 44,
                            alignment: Alignment.topCenter,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanUpdate: (details) {
                                final camera = _mapController.camera;
                                final currentOffset = camera
                                    .latLngToScreenOffset(_selected);
                                final nextPoint = camera.screenOffsetToLatLng(
                                  currentOffset + details.delta,
                                );
                                setState(() {
                                  _selected = nextPoint;
                                  _address = null;
                                });
                              },
                              onPanEnd: (_) => _resolveAddress(_selected),
                              child: const Icon(
                                Icons.location_pin,
                                color: AppColors.primary,
                                size: 44,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: AppSpacing.xs,
                  bottom: AppSpacing.xs,
                  child: Column(
                    children: [
                      Material(
                        color: colorScheme.surface,
                        elevation: 2,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Perbesar peta',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _mapController.move(
                            _mapController.camera.center,
                            (_mapController.camera.zoom + 1).clamp(3, 19),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Material(
                        color: colorScheme.surface,
                        elevation: 2,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Perkecil peta',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _mapController.move(
                            _mapController.camera.center,
                            (_mapController.camera.zoom - 1).clamp(3, 19),
                          ),
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (_sheetError != null)
            Text(
              _sheetError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
              ),
              textAlign: TextAlign.center,
            )
          else
            Text(
              _isResolvingAddress
                  ? 'Mengambil alamat...'
                  : (_address ??
                        'Alamat tidak tersedia (koordinat siap dipakai)'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 2),
          Text(
            'Lat: ${_selected.latitude.toStringAsFixed(6)}  •  Lng: ${_selected.longitude.toStringAsFixed(6)}',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop((
                    latitude: _selected.latitude,
                    longitude: _selected.longitude,
                    address: _address,
                  )),
                  child: const Text('Simpan Lokasi'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
