/// Categories of recoverable errors surfaced to the UI in Indonesian.
enum AppErrorType {
  validation,
  missingToken,
  network,
  timeout,
  rateLimited,
  cityNotFound,
  invalidData,
  serviceUnavailable,
}

/// User-safe application exception without sensitive URLs, tokens, or traces.
class AppException implements Exception {
  const AppException(this.message, {required this.type});

  final String message;
  final AppErrorType type;

  @override
  String toString() => message;
}
