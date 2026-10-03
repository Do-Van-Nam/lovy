import 'package:flutter/material.dart';

/// Lovy color tokens — ported 1:1 from the Claude Design "Couple App"
/// `.thm` block (a pink re-theme of the Locket design system).
///
/// Two modes are defined: light (`.thm[data-mode="light"]`) and dark
/// (the base `.thm` rules). Every surface/text token maps to a CSS
/// custom property of the same name, e.g. [surface1] == `--lk-surface-1`.
@immutable
class LovyColors extends ThemeExtension<LovyColors> {
  const LovyColors({
    required this.accent,
    required this.accentStrong,
    required this.accentDim,
    required this.onAccent,
    required this.bg,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.surface4,
    required this.hairline,
    required this.scrim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.danger,
    required this.success,
    required this.white,
    required this.glowAccent,
    required this.shadowFloat,
    required this.shadowSheet,
  });

  /// `--lk-accent`
  final Color accent;

  /// `--lk-accent-strong` — hover/pressed accent.
  final Color accentStrong;

  /// `--lk-accent-dim` — translucent accent wash.
  final Color accentDim;

  /// `--lk-on-accent` — foreground on top of [accent].
  final Color onAccent;

  /// `--lk-bg` — app background.
  final Color bg;

  /// `--lk-surface-1` … `--lk-surface-4`, lowest to highest elevation.
  final Color surface1;
  final Color surface2;
  final Color surface3;
  final Color surface4;

  /// `--lk-hairline` — 1px separator color.
  final Color hairline;

  /// `--lk-scrim` — modal backdrop.
  final Color scrim;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  final Color danger;
  final Color success;
  final Color white;

  /// `--lk-glow-accent`
  final List<BoxShadow> glowAccent;

  /// `--lk-shadow-float` — raised cards, tab bar.
  final List<BoxShadow> shadowFloat;

  /// `--lk-shadow-sheet` — bottom sheet lift.
  final List<BoxShadow> shadowSheet;

  static const Color _accent = Color(0xFFFF5C8A);
  static const Color _accentStrong = Color(0xFFF5417A);
  static const Color _onAccent = Color(0xFFFFFFFF);
  static const Color _danger = Color(0xFFFF3B30);
  static const Color _success = Color(0xFF34C759);

  /// `.thm[data-mode="light"]`
  static const LovyColors light = LovyColors(
    accent: _accent,
    accentStrong: _accentStrong,
    accentDim: Color(0x2EFF5C8A), // rgba(255,92,138,0.18)
    onAccent: _onAccent,
    bg: Color(0xFFFFF6F9),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFFFF0F5),
    surface3: Color(0xFFFFE3EC),
    surface4: Color(0xFFFFD2E0),
    hairline: Color(0x17180C10), // rgba(24,12,16,0.09)
    scrim: Color(0x59000000), // rgba(0,0,0,0.35)
    textPrimary: Color(0xFF1A1114),
    textSecondary: Color(0x9E1A1114), // rgba(26,17,20,0.62)
    textTertiary: Color(0x6B1A1114), // rgba(26,17,20,0.42)
    danger: _danger,
    success: _success,
    white: Color(0xFFFFFFFF),
    glowAccent: [
      BoxShadow(color: Color(0x59FF5C8A), blurRadius: 28, spreadRadius: 0),
    ],
    shadowFloat: [
      BoxShadow(
        color: Color(0x2ED6608A), // rgba(214,96,138,0.18)
        blurRadius: 30,
        offset: Offset(0, 10),
      ),
    ],
    shadowSheet: [
      BoxShadow(
        color: Color(0x2ED6608A),
        blurRadius: 40,
        offset: Offset(0, -8),
      ),
    ],
  );

  /// Base `.thm` (dark-first).
  static const LovyColors dark = LovyColors(
    accent: _accent,
    accentStrong: _accentStrong,
    accentDim: Color(0x2EFF5C8A),
    onAccent: _onAccent,
    bg: Color(0xFF0E0709),
    surface1: Color(0xFF191114),
    surface2: Color(0xFF221619),
    surface3: Color(0xFF2E1E23),
    surface4: Color(0xFF3B262D),
    hairline: Color(0x17FFFFFF), // rgba(255,255,255,0.09)
    scrim: Color(0x8C000000), // rgba(0,0,0,0.55)
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0x9EFFFFFF), // rgba(255,255,255,0.62)
    textTertiary: Color(0x66FFFFFF), // rgba(255,255,255,0.40)
    danger: _danger,
    success: _success,
    white: Color(0xFFFFFFFF),
    glowAccent: [
      BoxShadow(color: Color(0x59FF5C8A), blurRadius: 28),
    ],
    shadowFloat: [
      BoxShadow(color: Color(0x80000000), blurRadius: 24, offset: Offset(0, 6)),
    ],
    shadowSheet: [
      BoxShadow(
        color: Color(0x99000000),
        blurRadius: 40,
        offset: Offset(0, -12),
      ),
    ],
  );

  @override
  LovyColors copyWith({
    Color? accent,
    Color? accentStrong,
    Color? accentDim,
    Color? onAccent,
    Color? bg,
    Color? surface1,
    Color? surface2,
    Color? surface3,
    Color? surface4,
    Color? hairline,
    Color? scrim,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? danger,
    Color? success,
    Color? white,
    List<BoxShadow>? glowAccent,
    List<BoxShadow>? shadowFloat,
    List<BoxShadow>? shadowSheet,
  }) {
    return LovyColors(
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      accentDim: accentDim ?? this.accentDim,
      onAccent: onAccent ?? this.onAccent,
      bg: bg ?? this.bg,
      surface1: surface1 ?? this.surface1,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      surface4: surface4 ?? this.surface4,
      hairline: hairline ?? this.hairline,
      scrim: scrim ?? this.scrim,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      white: white ?? this.white,
      glowAccent: glowAccent ?? this.glowAccent,
      shadowFloat: shadowFloat ?? this.shadowFloat,
      shadowSheet: shadowSheet ?? this.shadowSheet,
    );
  }

  @override
  LovyColors lerp(ThemeExtension<LovyColors>? other, double t) {
    if (other is! LovyColors) return this;
    return LovyColors(
      accent: Color.lerp(accent, other.accent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      accentDim: Color.lerp(accentDim, other.accentDim, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface1: Color.lerp(surface1, other.surface1, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      surface4: Color.lerp(surface4, other.surface4, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
      white: Color.lerp(white, other.white, t)!,
      glowAccent: BoxShadow.lerpList(glowAccent, other.glowAccent, t)!,
      shadowFloat: BoxShadow.lerpList(shadowFloat, other.shadowFloat, t)!,
      shadowSheet: BoxShadow.lerpList(shadowSheet, other.shadowSheet, t)!,
    );
  }
}

/// Reads [LovyColors] off the current theme.
extension LovyColorsX on BuildContext {
  LovyColors get c => Theme.of(this).extension<LovyColors>()!;
}
