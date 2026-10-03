import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'lovy_colors.dart';
import 'lovy_tokens.dart';

/// Builds the [ThemeData] for each mode from the Lovy tokens.
abstract final class LovyTheme {
  static ThemeData light() => _build(LovyColors.light, Brightness.light);
  static ThemeData dark() => _build(LovyColors.dark, Brightness.dark);

  static ThemeData _build(LovyColors c, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[c],
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: brightness,
      ).copyWith(
        primary: c.accent,
        onPrimary: c.onAccent,
        surface: c.surface1,
        onSurface: c.textPrimary,
        error: c.danger,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: LovyType.family,
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accentDim,
        selectionHandleColor: c.accent,
      ),
      dividerTheme: DividerThemeData(color: c.hairline, space: 1, thickness: 1),
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
