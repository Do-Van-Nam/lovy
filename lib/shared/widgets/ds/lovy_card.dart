import 'package:flutter/material.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-card` variants.
enum LovyCardVariant { raised, flat, outlined }

/// Rounded surface container — port of the Locket `Card`.
class LovyCard extends StatelessWidget {
  const LovyCard({
    super.key,
    required this.child,
    this.variant = LovyCardVariant.raised,
    this.padded = false,
    this.onTap,
  });

  final Widget child;
  final LovyCardVariant variant;

  /// `.lk-card--pad` (16px).
  final bool padded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final decoration = BoxDecoration(
      color: switch (variant) {
        LovyCardVariant.raised => c.surface2,
        LovyCardVariant.flat => c.surface1,
        LovyCardVariant.outlined => Colors.transparent,
      },
      border: variant == LovyCardVariant.outlined
          ? Border.all(color: c.hairline)
          : null,
      borderRadius: BorderRadius.circular(LovyRadius.lg),
    );

    final box = Container(
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      padding: padded ? EdgeInsets.all(LovySpace.s4) : null,
      child: child,
    );

    if (onTap == null) return box;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: box,
    );
  }
}
