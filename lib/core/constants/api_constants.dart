import 'package:flutter/foundation.dart';

/// The server a build talks to.
enum AppEnvironment { dev, prod }

/// Where the Lovy API lives and how long to wait for it.
///
/// Pick the environment with `--dart-define=APP_ENV=dev|prod`. Without it,
/// release builds use prod, debug and profile builds use dev.
///
/// `--dart-define=API_BASE_URL=http://192.168.1.10:4000/api/v1` overrides
/// the URL of either environment, e.g. for a local API on a real device.
class ApiConstants {
  ApiConstants._();

  // static const String _envName = String.fromEnvironment('APP_ENV');
  static const String _envName = 'prod';
  static const String _urlOverride = String.fromEnvironment('API_BASE_URL');

  static const String _prodBaseUrl =
      'https://api-gamma-blond-94.vercel.app/api/v1';

  static AppEnvironment get environment => switch (_envName) {
    'dev' => AppEnvironment.dev,
    'prod' => AppEnvironment.prod,
    '' => kReleaseMode ? AppEnvironment.prod : AppEnvironment.dev,
    _ => throw StateError('APP_ENV must be dev or prod, got "$_envName"'),
  };

  /// Base URL including the `/api/v1` prefix, without a trailing slash.
  static String get baseUrl {
    if (_urlOverride.isNotEmpty) return _urlOverride;
    return switch (environment) {
      AppEnvironment.dev => _devBaseUrl,
      AppEnvironment.prod => _prodBaseUrl,
    };
  }

  /// The local API. The Android emulator reaches the host machine through
  /// `10.0.2.2`.
  static String get _devBaseUrl {
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '192.168.2.101'
        : 'localhost';
    return 'http://$host:4000/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Photo uploads go straight to storage and can be large.
  static const Duration uploadTimeout = Duration(minutes: 2);

  /// Refresh the access token this long before it actually expires.
  static const Duration accessTokenLeeway = Duration(seconds: 30);
}
