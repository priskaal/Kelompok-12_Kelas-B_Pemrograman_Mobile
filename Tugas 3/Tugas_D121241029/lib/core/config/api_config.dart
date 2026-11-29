/// Configuration for the WAQI REST API endpoint and runtime token.
class ApiConfig {
  ApiConfig._();

  static const String appName = 'udaradisana';
  static const String appVersion = '1.0.0';

  /// Provided at build/run time via `--dart-define=WAQI_TOKEN=...`.
  static const String waqiToken = String.fromEnvironment('WAQI_TOKEN');

  static const Duration requestTimeout = Duration(seconds: 15);

  static bool hasValidToken(String token) => token.trim().isNotEmpty;

  /// Builds the WAQI feed URI safely with URL-encoded path segments and query.
  static Uri buildFeedUri(String city, {String token = waqiToken}) {
    final trimmedCity = city.trim();
    return Uri(
      scheme: 'https',
      host: 'api.waqi.info',
      pathSegments: ['feed', trimmedCity, ''],
      queryParameters: {'token': token.trim()},
    );
  }
}
