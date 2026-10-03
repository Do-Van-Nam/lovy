import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-sheet` — grabber, centred title block, then the body.
///
/// Present it with [show], which supplies the scrim and rounded clip
/// used across the design.
class LovyBottomSheet extends StatelessWidget {
  const LovyBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.footer,
    this.grabber = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? footer;
  final bool grabber;

  /// Opens [builder] as a Lovy-styled modal bottom sheet.
  ///
  /// [onVisibilityChanged] brackets the sheet's lifetime, letting the
  /// shell fade out the floating tab bar while the sheet is up.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    ValueChanged<bool>? onVisibilityChanged,
  }) {
    final c = context.c;
    onVisibilityChanged?.call(true);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: c.scrim,
      // The shell paints the floating tab bar inside its own body, so the
      // sheet must go on the root navigator to cover it.
      useRootNavigator: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.92,
          ),
          child: builder(ctx),
        ),
      ),
    ).whenComplete(() => onVisibilityChanged?.call(false));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        LovySpace.s4,
        LovySpace.s3,
        LovySpace.s4,
        LovySpace.s6,
      ),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LovyRadius.sheet),
        ),
        boxShadow: c.shadowSheet,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (grabber) ...[
                Center(
                  child: Container(
                    width: 56.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: c.surface4,
                      borderRadius: BorderRadius.circular(LovyRadius.pill),
                    ),
                  ),
                ),
                SizedBox(height: LovySpace.s4),
              ],
              if (title != null || subtitle != null) ...[
                if (title != null)
                  Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: LovyType.title2.copyWith(color: c.textPrimary),
                  ),
                if (subtitle != null) ...[
                  SizedBox(height: LovySpace.s2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: LovyType.callout.copyWith(color: c.textSecondary),
                  ),
                ],
                SizedBox(height: LovySpace.s5),
              ],
              child,
              if (footer != null) ...[
                SizedBox(height: LovySpace.s6),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
