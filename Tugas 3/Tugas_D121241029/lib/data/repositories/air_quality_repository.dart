import 'package:flutter/material.dart';

import '../models/air_quality_data.dart';
import '../services/air_quality_api_service.dart';
import '../services/local_storage_service.dart';

/// Coordinates WAQI API fetching and local preference persistence.
class AirQualityRepository {
  AirQualityRepository({
    required this.apiService,
    required this.storageService,
  });

  final AirQualityApiService apiService;
  final LocalStorageService storageService;

  Future<AirQualityData> fetchCityAirQuality(String city) =>
      apiService.fetchCityAirQuality(city);

  Future<String?> loadLastSearchedCity() =>
      storageService.getLastSearchedCity();

  Future<bool> saveLastSearchedCity(String city) =>
      storageService.saveLastSearchedCity(city);

  Future<bool> clearLastSearchedCity() =>
      storageService.clearLastSearchedCity();

  Future<ThemeMode> loadThemeMode() => storageService.getThemeMode();

  Future<bool> saveThemeMode(ThemeMode mode) =>
      storageService.saveThemeMode(mode);

  void dispose() => apiService.dispose();
}
