import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The API session: a short-lived access JWT plus the rotating refresh
/// token that renews it.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
  });

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;

  bool accessValid(DateTime now, Duration leeway) =>
      accessTokenExpiresAt.subtract(leeway).isAfter(now);

  bool refreshValid(DateTime now) => refreshTokenExpiresAt.isAfter(now);

  /// Reads the token fields of an `AuthResponse`.
  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
        accessToken: json['accessToken'] as String,
        accessTokenExpiresAt:
            DateTime.parse(json['accessTokenExpiresAt'] as String),
        refreshToken: json['refreshToken'] as String,
        refreshTokenExpiresAt:
            DateTime.parse(json['refreshTokenExpiresAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'accessTokenExpiresAt': accessTokenExpiresAt.toIso8601String(),
        'refreshToken': refreshToken,
        'refreshTokenExpiresAt': refreshTokenExpiresAt.toIso8601String(),
      };
}

/// Keeps [AuthTokens] in the platform keystore (Keychain / Keystore) and
/// mirrors them in memory so every request does not hit the disk.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'lovy.session';

  AuthTokens? _cached;
  bool _loaded = false;

  AuthTokens? get current => _cached;

  Future<AuthTokens?> read() async {
    if (_loaded) return _cached;
    try {
      final raw = await _storage.read(key: _key);
      _cached = raw == null
          ? null
          : AuthTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // A keystore reset (e.g. restored backup) leaves unreadable data:
      // treat it as signed out rather than crashing on launch.
      _cached = null;
      await _storage.delete(key: _key);
    }
    _loaded = true;
    return _cached;
  }

  Future<void> save(AuthTokens tokens) async {
    _cached = tokens;
    _loaded = true;
    await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
  }

  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _key);
  }
}
