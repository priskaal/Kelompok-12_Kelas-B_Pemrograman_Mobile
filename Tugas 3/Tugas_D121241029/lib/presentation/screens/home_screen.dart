import 'package:flutter/material.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/air_quality_data.dart';
import '../../data/repositories/air_quality_repository.dart';
import '../widgets/aqi_card.dart';
import '../widgets/bento_block.dart';
import '../widgets/city_search_field.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/health_advice_card.dart';
import '../widgets/loading_view.dart';
import '../widgets/pollutant_card.dart';

/// Main air quality dashboard backed by `FutureBuilder<AirQualityData>`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    this.initialSavedCity,
    this.onSavedCityChanged,
  });

  final AirQualityRepository repository;
  final String? initialSavedCity;
  final ValueChanged<String?>? onSavedCityChanged;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();

  Future<AirQualityData>? _airQualityFuture;
  String? _lastAttemptedCity;
  String? _validationMessage;
  bool _isRequestInFlight = false;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    final initialCity = widget.initialSavedCity?.trim();
    if (initialCity != null && initialCity.isNotEmpty) {
      _cityController.text = initialCity;
      _startSearch(initialCity);
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  /// Resets the dashboard to the initial state when saved city is cleared.
  void resetToInitial() {
    if (!mounted) return;
    setState(() {
      _requestGeneration++;
      _cityController.clear();
      _lastAttemptedCity = null;
      _airQualityFuture = null;
      _validationMessage = null;
      _isRequestInFlight = false;
    });
  }

  void _handleSearchSubmit() {
    final trimmed = _cityController.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _validationMessage = 'Masukkan nama kota terlebih dahulu.';
      });
      return;
    }
    _startSearch(trimmed);
  }

  void _handleSuggestedCity(String city) {
    _cityController.text = city;
    _startSearch(city);
  }

  Future<void> _handleRefresh() async {
    final target = _lastAttemptedCity ?? _cityController.text.trim();
    if (target.isEmpty) return;
    _startSearch(target);
    try {
      await _airQualityFuture;
    } catch (_) {
      // FutureBuilder displays the error state cleanly.
    }
  }

  void _startSearch(String rawCity) {
    final city = rawCity.trim();
    if (city.isEmpty) return;

    final generation = ++_requestGeneration;
    // Create the Future once per deliberate search/refresh, never in build().
    // ignore() avoids an uncaught-zone report if the future fails before build().
    final future = _executeSearch(city, generation)..ignore();

    setState(() {
      _validationMessage = null;
      _lastAttemptedCity = city;
      _isRequestInFlight = true;
      _airQualityFuture = future;
    });
  }

  Future<AirQualityData> _executeSearch(String city, int generation) async {
    try {
      final result = await widget.repository.fetchCityAirQuality(city);
      if (!mounted || generation != _requestGeneration) {
        return result;
      }

      // Persist valid last city outside FutureBuilder's builder.
      final saved = await widget.repository.saveLastSearchedCity(city);
      if (mounted && generation == _requestGeneration) {
        setState(() {
          _isRequestInFlight = false;
        });
        if (saved) {
          widget.onSavedCityChanged?.call(city);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Data berhasil dimuat, tetapi kota terakhir gagal disimpan di perangkat.',
              ),
            ),
          );
        }
      }
      return result;
    } catch (error) {
      if (mounted && generation == _requestGeneration) {
        setState(() {
          _isRequestInFlight = false;
        });
      }
      rethrow;
    }
  }

  String _readableError(Object? error) {
    if (error is AppException) return error.message;
    return 'Layanan kualitas udara sedang tidak tersedia. Coba lagi nanti.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: colors.accentLavender,
        backgroundColor: colors.blockSurface,
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
          children: [
            _HeaderBlock(
              canRefresh:
                  !_isRequestInFlight &&
                  (_lastAttemptedCity != null &&
                      _lastAttemptedCity!.isNotEmpty),
              onRefresh: _handleRefresh,
            ),
            const SizedBox(height: 6),
            CitySearchField(
              controller: _cityController,
              onSubmitted: _handleSearchSubmit,
              validationMessage: _validationMessage,
              isBusy: _isRequestInFlight,
            ),
            const SizedBox(height: 6),
            FutureBuilder<AirQualityData>(
              future: _airQualityFuture,
              builder: (context, snapshot) {
                if (_airQualityFuture == null) {
                  return EmptyView(onCitySelected: _handleSuggestedCity);
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LoadingView(cityName: _lastAttemptedCity);
                }

                if (snapshot.hasError) {
                  return ErrorView(
                    message: _readableError(snapshot.error),
                    onRetry: () {
                      final retryCity =
                          _lastAttemptedCity ?? _cityController.text.trim();
                      if (retryCity.isNotEmpty) {
                        _startSearch(retryCity);
                      }
                    },
                  );
                }

                if (snapshot.hasData) {
                  final data = snapshot.data!;
                  return Column(
                    children: [
                      AqiCard(
                        data: data,
                        searchedCity: _lastAttemptedCity ?? '',
                      ),
                      const SizedBox(height: 6),
                      HealthAdviceCard(category: data.category),
                      const SizedBox(height: 6),
                      PollutantGrid(subIndices: data.pollutantSubIndices),
                    ],
                  );
                }

                return EmptyView(onCitySelected: _handleSuggestedCity);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBlock extends StatelessWidget {
  const _HeaderBlock({required this.canRefresh, required this.onRefresh});

  final bool canRefresh;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return BentoBlock(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.blockElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.air_rounded,
              color: colors.accentLavender,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'udaradisana',
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'Pantau kualitas udara',
                  style: TextStyle(
                    color: colors.onBlockSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.accentLavender,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'US AQI',
              style: TextStyle(
                color: colors.onAccentLavender,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: canRefresh ? onRefresh : null,
            icon: Icon(
              Icons.refresh_rounded,
              color: canRefresh
                  ? colors.onBlockPrimary
                  : colors.onBlockSecondary.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}
