import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` once [SharedPreferences] has been opened.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);

/// Persisted light/dark preference. The design ships both modes, so the
/// user picks one explicitly rather than following the system.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;
  static const _key = 'lovy.themeMode';

  static ThemeMode _read(SharedPreferences prefs) {
    return switch (prefs.getString(_key)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(_key, mode.name);
  }

  Future<void> toggle() =>
      set(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(sharedPreferencesProvider));
});

/// Persisted app language — Vietnamese by default, as in the design.
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;
  static const _key = 'lovy.locale';

  static Locale _read(SharedPreferences prefs) =>
      Locale(prefs.getString(_key) ?? 'vi');

  Future<void> set(Locale locale) async {
    state = locale;
    await _prefs.setString(_key, locale.languageCode);
  }

  /// The settings sheet exposes language as a VI/EN switch.
  Future<void> setEnglish(bool english) =>
      set(Locale(english ? 'en' : 'vi'));
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.watch(sharedPreferencesProvider));
});

/// Notification toggle in the settings sheet.
class NotificationsNotifier extends StateNotifier<bool> {
  NotificationsNotifier(this._prefs)
      : super(_prefs.getBool(_key) ?? true);

  final SharedPreferences _prefs;
  static const _key = 'lovy.notifications';

  Future<void> set(bool value) async {
    state = value;
    await _prefs.setBool(_key, value);
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, bool>((ref) {
  return NotificationsNotifier(ref.watch(sharedPreferencesProvider));
});

/// True while a Lovy bottom sheet is on screen. The shell paints the
/// floating tab bar inside its own body, so it fades the bar out while a
/// sheet covers the screen.
final sheetOpenProvider = StateProvider<bool>((ref) => false);
