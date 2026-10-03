import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import 'press_scale.dart';

/// `.lk-chip` tones.
enum LovyChipTone { neutral, accent, selected }

/// Pill chip — port of the Locket `Chip`.
class LovyChip extends StatelessWidget {
  const LovyChip({
    super.key,
    required this.label,
    this.onTap,
    this.tone = LovyChipTone.neutral,
    this.small = false,
    this.startIcon,
    this.dropdown = false,
  });

  final String label;
  final VoidCallback? onTap;
  final LovyChipTone tone;

  /// `.lk-chip--sm`
  final bool small;
  final Widget? startIcon;
  final bool dropdown;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (Color bg, Color fg) = switch (tone) {
      LovyChipTone.neutral => (c.surface3, c.textPrimary),
      LovyChipTone.accent => (c.surface3, c.accent),
      LovyChipTone.selected => (c.accent, c.onAccent),
    };

    return PressScale(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: LovyMotion.base,
        curve: LovyMotion.ease,
        height: (small ? 36 : 44).h,
        padding: EdgeInsets.symmetric(horizontal: (small ? 16 : 20).w),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(LovyRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (startIcon != null) ...[
              IconTheme.merge(
                data: IconThemeData(color: fg, size: 18.sp),
                child: startIcon!,
              ),
              SizedBox(width: LovySpace.s2),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: LovyType.family,
                fontSize: (small ? 15 : 17).sp,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
            if (dropdown) ...[
              SizedBox(width: LovySpace.s2),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16.sp, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}
