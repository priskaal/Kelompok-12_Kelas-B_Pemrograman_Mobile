import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../../core/errors/app_exception.dart';
import '../models/air_quality_data.dart';

/// Client for WAQI city feed endpoint (R01: REST API integration).
class AirQualityApiService {
  AirQualityApiService({http.Client? client, String? token, Duration? timeout})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _token = token ?? ApiConfig.waqiToken,
      _timeout = timeout ?? ApiConfig.requestTimeout;

  final http.Client _client;
  final bool _ownsClient;
  final String _token;
  final Duration _timeout;

  /// Fetches the latest available monitoring station reading for [city].
  Future<AirQualityData> fetchCityAirQuality(String city) async {
    final trimmedCity = city.trim();
    if (trimmedCity.isEmpty) {
      throw const AppException(
        'Masukkan nama kota terlebih dahulu.',
        type: AppErrorType.validation,
      );
    }

    if (!ApiConfig.hasValidToken(_token)) {
      throw const AppException(
        'Token API belum dikonfigurasi.',
        type: AppErrorType.missingToken,
      );
    }

    final uri = ApiConfig.buildFeedUri(trimmedCity, token: _token);

    late final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const AppException(
        'Permintaan melebihi batas waktu. Periksa koneksi lalu coba lagi.',
        type: AppErrorType.timeout,
      );
    } on SocketException {
      throw const AppException(
        'Tidak ada koneksi internet. Periksa jaringan dan coba lagi.',
        type: AppErrorType.network,
      );
    } on http.ClientException {
      throw const AppException(
        'Tidak dapat terhubung ke layanan kualitas udara. Periksa jaringan Anda.',
        type: AppErrorType.network,
      );
    }

    if (response.statusCode == 429) {
      throw const AppException(
        'Permintaan terlalu banyak. Coba lagi nanti.',
        type: AppErrorType.rateLimited,
      );
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const AppException(
        'Token API tidak valid atau tidak memiliki akses.',
        type: AppErrorType.missingToken,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const AppException(
        'Layanan kualitas udara sedang tidak tersedia.',
        type: AppErrorType.serviceUnavailable,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const AppException(
        'Respons layanan kualitas udara tidak dapat dibaca.',
        type: AppErrorType.invalidData,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AppException(
        'Format data kualitas udara tidak sesuai.',
        type: AppErrorType.invalidData,
      );
    }

    final status = decoded['status'];
    if (status != 'ok') {
      throw _mapProviderError(decoded['data']);
    }

    final dataRaw = decoded['data'];
    if (dataRaw is! Map) {
      throw const AppException(
        'Data stasiun kualitas udara tidak tersedia.',
        type: AppErrorType.invalidData,
      );
    }

    final dataMap = dataRaw is Map<String, dynamic>
        ? dataRaw
        : Map<String, dynamic>.from(dataRaw);
    return AirQualityData.fromWaqiData(dataMap);
  }

  AppException _mapProviderError(Object? providerData) {
    final detail = providerData is String
        ? providerData.trim().toLowerCase()
        : '';
    if (detail.contains('invalid key') || detail.contains('token')) {
      return const AppException(
        'Token API tidak valid atau belum dikonfigurasi.',
        type: AppErrorType.missingToken,
      );
    }
    if (detail.contains('unknown station') || detail.contains('not found')) {
      return const AppException(
        'Data kualitas udara untuk kota ini tidak tersedia.',
        type: AppErrorType.cityNotFound,
      );
    }
    if (detail.contains('over quota') || detail.contains('rate')) {
      return const AppException(
        'Permintaan terlalu banyak. Coba lagi nanti.',
        type: AppErrorType.rateLimited,
      );
    }
    return const AppException(
      'Layanan kualitas udara sedang tidak tersedia.',
      type: AppErrorType.serviceUnavailable,
    );
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
