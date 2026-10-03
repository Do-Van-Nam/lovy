import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Thin singleton wrapper over [Logger] used across the app.
class AppLogger {
  factory AppLogger() => _instance;
  AppLogger._internal();

  static final AppLogger _instance = AppLogger._internal();

  final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 5),
    level: kReleaseMode ? Level.warning : Level.debug,
  );

  void logInfo(dynamic message) => _logger.i(message);
  void logDebug(dynamic message) => _logger.d(message);
  void logWarning(dynamic message) => _logger.w(message);

  void logError(dynamic message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
