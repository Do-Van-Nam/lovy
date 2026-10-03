import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/couple.dart';
import '../models/memory.dart';
import '../models/partner.dart';

/// Persists the couple profile and their memories in
/// [SharedPreferences] as JSON, seeding first-run data that matches the
/// Claude Design document.
class LovyRepository {
  LovyRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kCouple = 'lovy.couple';
  static const _kMemories = 'lovy.memories';
  static const _kOnboarded = 'lovy.onboarded';

  /// Whether the couple has been through onboarding. Installs from before
  /// onboarding existed count as done once they have a saved couple.
  bool get isOnboarded =>
      _prefs.getBool(_kOnboarded) ?? _prefs.containsKey(_kCouple);

  Future<void> setOnboarded() => _prefs.setBool(_kOnboarded, true);

  Couple loadCouple() {
    final raw = _prefs.getString(_kCouple);
    if (raw == null) return seedCouple;
    try {
      return Couple.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return seedCouple;
    }
  }

  Future<void> saveCouple(Couple couple) =>
      _prefs.setString(_kCouple, jsonEncode(couple.toJson()));

  List<Memory> loadMemories() {
    final raw = _prefs.getString(_kMemories);
    if (raw == null) return seedMemories;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Memory.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return seedMemories;
    }
  }

  Future<void> saveMemories(List<Memory> memories) => _prefs.setString(
        _kMemories,
        jsonEncode(memories.map((m) => m.toJson()).toList()),
      );

  /// The couple shown in the design: Đức Minh & Ngọc Lan, together
  /// since 01.03.2023.
  static final Couple seedCouple = Couple(
    you: Partner(
      id: 'you',
      name: 'Đức Minh',
      nickname: 'Gấu',
      birthday: DateTime(2000, 7, 14),
      avatar: 'assets/images/demo/a1.png',
    ),
    partner: Partner(
      id: 'partner',
      name: 'Ngọc Lan',
      nickname: 'Mèo',
      birthday: DateTime(2001, 11, 2),
      avatar: 'assets/images/demo/a2.png',
    ),
    since: DateTime(2023, 3, 1),
  );

  /// The four memories on the home coverflow, newest first.
  static final List<Memory> seedMemories = [
    Memory(
      id: 'm1',
      title: 'Cà phê sáng cùng em',
      date: DateTime(2026, 9, 9),
      cover: 'assets/images/demo/ph-4.png',
      note: 'Quán quen, bàn quen, và em ngồi đối diện.',
      photos: const [
        'assets/images/demo/ph-4.png',
        'assets/images/demo/ph-10.png',
        'assets/images/demo/ph-7.png',
      ],
    ),
    Memory(
      id: 'm2',
      title: 'Đi biển Vũng Tàu',
      date: DateTime(2026, 8, 31),
      cover: 'assets/images/demo/ph-9.png',
      note: 'Nắng to, nước mát, em cười suốt cả buổi chiều. '
          'Hẹn hè sau mình lại đi.',
      photos: const [
        'assets/images/demo/ph-9.png',
        'assets/images/demo/ph-5.png',
        'assets/images/demo/ph-8.png',
        'assets/images/demo/ph-3.png',
        'assets/images/demo/ph-6.png',
        'assets/images/demo/ph-11.png',
      ],
    ),
    Memory(
      id: 'm3',
      title: 'Xem phim khuya',
      date: DateTime(2026, 8, 18),
      cover: 'assets/images/demo/ph-2.png',
      note: 'Phim dở nhưng vẫn vui vì có em.',
      photos: const [
        'assets/images/demo/ph-2.png',
        'assets/images/demo/ph-12.png',
      ],
    ),
    Memory(
      id: 'm4',
      title: 'Sinh nhật em',
      date: DateTime(2025, 11, 2),
      cover: 'assets/images/demo/ph-6.png',
      note: 'Bánh kem cháy nến, ước điều gì cũng được — miễn có nhau.',
      photos: const [
        'assets/images/demo/ph-6.png',
        'assets/images/demo/ph-1.png',
      ],
    ),
  ];
}
