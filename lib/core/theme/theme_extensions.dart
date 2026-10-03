import 'package:flutter/material.dart';
import 'app_color_ext.dart';

extension ThemeContextExt on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppColorExt get appColors => Theme.of(this).extension<AppColorExt>()!;
}
