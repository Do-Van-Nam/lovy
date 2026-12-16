import 'package:flutter/foundation.dart';

/// The signed-in account (`GET /me`).
@immutable
class Me {
  const Me({
    required this.id,
    this.email,
    this.emailVerified = false,
    this.displayName,
    this.photoUrl,
    this.provider = 'password',
    this.locale = 'vi',
    this.themeMode = 'light',
    this.notificationsEnabled = true,
    this.coupleId,
  });

  final String id;
  final String? email;
  final bool emailVerified;
  final String? displayName;
  final String? photoUrl;

  /// `google`, `facebook` or `password`.
  final String provider;
  final String locale;
  final String themeMode;
  final bool notificationsEnabled;

  /// Null until the user creates or joins a couple.
  final String? coupleId;

  bool get hasCouple => coupleId != null;

  factory Me.fromJson(Map<String, dynamic> json) => Me(
        id: json['id'] as String,
        email: json['email'] as String?,
        emailVerified: json['emailVerified'] as bool? ?? false,
        displayName: json['displayName'] as String?,
        photoUrl: json['photoUrl'] as String?,
        provider: json['provider'] as String? ?? 'password',
        locale: json['locale'] as String? ?? 'vi',
        themeMode: json['themeMode'] as String? ?? 'light',
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        coupleId: json['coupleId'] as String?,
      );

  Me withCoupleId(String? coupleId) => Me(
        id: id,
        email: email,
        emailVerified: emailVerified,
        displayName: displayName,
        photoUrl: photoUrl,
        provider: provider,
        locale: locale,
        themeMode: themeMode,
        notificationsEnabled: notificationsEnabled,
        coupleId: coupleId,
      );
}
