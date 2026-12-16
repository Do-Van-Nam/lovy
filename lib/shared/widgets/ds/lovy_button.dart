import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import 'press_scale.dart';

/// `.lk-btn` variants.
enum LovyButtonVariant { primary, secondary, white, ghost, danger }

/// `.lk-btn--sm | --md | --lg`
enum LovyButtonSize { sm, md, lg }

/// Pill button — port of the Locket `Button` component.
class LovyButton extends StatelessWidget {
  const LovyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = LovyButtonVariant.primary,
    this.size = LovyButtonSize.md,
    this.block = false,
    this.startIcon,
    this.endIcon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final LovyButtonVariant variant;
  final LovyButtonSize size;
  final bool block;
  final Widget? startIcon;
  final Widget? endIcon;

  /// Shows a spinner in place of the label and ignores taps.
  final bool loading;

  double get _height => switch (size) {
        LovyButtonSize.sm => 36,
        LovyButtonSize.md => 48,
        LovyButtonSize.lg => 60,
      };

  double get _padH => switch (size) {
        LovyButtonSize.sm => 16,
        LovyButtonSize.md => 24,
        LovyButtonSize.lg => 32,
      };

  double get _fontSize => switch (size) {
        LovyButtonSize.sm => 15,
        LovyButtonSize.md => 17,
        LovyButtonSize.lg => 20,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onPressed != null || loading;

    final (Color bg, Color fg) = switch (variant) {
      LovyButtonVariant.primary => (c.accent, c.onAccent),
      LovyButtonVariant.secondary => (c.surface3, c.textPrimary),
      LovyButtonVariant.white => (c.white, const Color(0xFF000000)),
      LovyButtonVariant.ghost => (Colors.transparent, c.textSecondary),
      LovyButtonVariant.danger => (Colors.transparent, c.danger),
    };

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: PressScale(
        onTap: loading ? null : onPressed,
        scale: 0.97,
        child: Container(
          height: _height.h,
          width: block ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: _padH.w),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(LovyRadius.pill),
          ),
          child: Row(
            mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: loading
                ? [
                    SizedBox.square(
                      dimension: (_fontSize + 2).sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: fg,
                      ),
                    ),
                  ]
                : [
              if (startIcon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: fg, size: 20.sp),
                  child: startIcon!,
                ),
                SizedBox(width: LovySpace.s2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: _fontSize.sp,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              if (endIcon != null) ...[
                SizedBox(width: LovySpace.s2),
                IconTheme.merge(
                  data: IconThemeData(color: fg, size: 20.sp),
                  child: endIcon!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
