import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import 'press_scale.dart';

/// `.lk-iconbtn--sm | --md | --lg`
enum LovyIconButtonSize { sm, md, lg }

/// `.lk-iconbtn` variants: solid (default), plain, accent.
enum LovyIconButtonVariant { solid, plain, accent }

/// Circular icon button — port of the Locket `IconButton`.
///
/// The design uses `sm` at 40px rather than the stylesheet's 36px
/// (see the `hint-size="40px,40px"` annotations), so [sm] is 40.
class LovyIconButton extends StatelessWidget {
  const LovyIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = LovyIconButtonSize.md,
    this.variant = LovyIconButtonVariant.solid,
    this.tooltip,
    this.label,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final LovyIconButtonSize size;
  final LovyIconButtonVariant variant;
  final String? tooltip;

  /// Optional caption rendered under the button (`.lk-iconbtn__stack`).
  final String? label;

  double get _side => switch (size) {
        LovyIconButtonSize.sm => 40,
        LovyIconButtonSize.md => 52,
        LovyIconButtonSize.lg => 64,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (Color bg, Color fg) = switch (variant) {
      LovyIconButtonVariant.solid => (c.surface3, c.textPrimary),
      LovyIconButtonVariant.plain => (Colors.transparent, c.textPrimary),
      LovyIconButtonVariant.accent => (c.accent, c.onAccent),
    };

    Widget button = PressScale(
      onTap: onPressed,
      scale: 0.92,
      child: Container(
        width: _side.w,
        height: _side.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: IconTheme.merge(
          data: IconThemeData(color: fg, size: (_side * 0.5).sp),
          child: icon,
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    if (label == null) return button;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        button,
        SizedBox(height: LovySpace.s2),
        SizedBox(
          width: 96.w,
          child: Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: LovyType.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}
