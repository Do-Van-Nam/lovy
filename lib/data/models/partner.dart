import 'package:flutter/foundation.dart';

/// One half of the couple, as shown on the home screen partner card.
@immutable
class Partner {
  const Partner({
    required this.id,
    required this.name,
    required this.nickname,
    required this.birthday,
    this.avatar,
  });

  final String id;
  final String name;

  /// Shown in parentheses under the name, e.g. `Gấu`.
  final String nickname;
  final DateTime birthday;

  /// Asset path or a file path picked on the device.
  final String? avatar;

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
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nickname': nickname,
        'birthday': birthday.toIso8601String(),
        'avatar': avatar,
      };

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
        id: json['id'] as String,
        name: json['name'] as String,
        nickname: json['nickname'] as String? ?? '',
        birthday: DateTime.parse(json['birthday'] as String),
        avatar: json['avatar'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is Partner &&
      other.id == id &&
      other.name == name &&
      other.nickname == nickname &&
      other.birthday == birthday &&
      other.avatar == avatar;

  @override
  int get hashCode => Object.hash(id, name, nickname, birthday, avatar);
}
