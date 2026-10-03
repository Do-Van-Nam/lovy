import 'package:flutter/material.dart';

import '../theme/lovy_colors.dart';

/// Parses `#RRGGBB` strings into [Color]s, falling back to the Lovy
/// accent when the input is not a valid hex triplet.
class ColorParser {
  const ColorParser._();

  static Color fromHex(String value, {Color? fallback}) {
    final fb = fallback ?? LovyColors.light.accent;
    final normalized = value.trim().replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(normalized)) return fb;

    final colorValue = int.tryParse('FF$normalized', radix: 16);
    return colorValue == null ? fb : Color(colorValue);
  }
}
