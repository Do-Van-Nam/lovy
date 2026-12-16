import 'package:flutter/foundation.dart';

import '../../core/network/api_date.dart';

/// One half of the couple, as shown on the home screen partner card.
@immutable
class Partner {
  const Partner({
    required this.id,
    required this.name,
    required this.nickname,
    required this.birthday,
    this.avatar,
    this.avatarKey,
    this.linked = false,
  });

  final String id;
  final String name;

  /// Shown in parentheses under the name, e.g. `Gấu`.
  final String nickname;
  final DateTime birthday;

  /// URL of the uploaded avatar, or a file path picked on the device that
  /// has not been uploaded yet.
  final String? avatar;

  /// Storage key of the uploaded avatar (null while [avatar] is local).
  final String? avatarKey;

  /// True once an account is linked to this profile.
  final bool linked;

  /// Whole years since [birthday].
  int ageOn(DateTime now) {
    var age = now.year - birthday.year;
    final hadBirthday = now.month > birthday.month ||
        (now.month == birthday.month && now.day >= birthday.day);
    if (!hadBirthday) age--;
    return age;
  }

  Partner copyWith({
    String? name,
    String? nickname,
    DateTime? birthday,
    String? avatar,
  }) {
    return Partner(
      id: id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      birthday: birthday ?? this.birthday,
      avatar: avatar ?? this.avatar,
      avatarKey: avatarKey,
      linked: linked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nickname': nickname,
        'birthday': apiDate(birthday),
        'avatar': avatar,
        'avatarKey': avatarKey,
        'linked': linked,
      };

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
        id: json['id'] as String,
        name: json['name'] as String,
        nickname: json['nickname'] as String? ?? '',
        birthday: parseApiDate(json['birthday'] as String),
        avatar: json['avatar'] as String?,
        avatarKey: json['avatarKey'] as String?,
        linked: json['linked'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is Partner &&
      other.id == id &&
      other.name == name &&
      other.nickname == nickname &&
      other.birthday == birthday &&
      other.avatar == avatar &&
      other.avatarKey == avatarKey &&
      other.linked == linked;

  @override
  int get hashCode => Object.hash(id, name, nickname, birthday, avatar, avatarKey, linked);
}
