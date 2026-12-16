import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-sheet` — grabber, centred title block, then the body.
///
/// Present it with [show], which supplies the scrim and rounded clip
/// used across the design.
///
/// Swiping down dismisses it: from the grabber and title at any time, and
/// from the body once that is scrolled to its top.
class LovyBottomSheet extends StatefulWidget {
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
  State<LovyBottomSheet> createState() => _LovyBottomSheetState();
}

class _LovyBottomSheetState extends State<LovyBottomSheet>
    with SingleTickerProviderStateMixin {
  /// Past either of these, letting go dismisses the sheet.
  static const _dismissDistance = 120.0;
  static const _dismissVelocity = 700.0;

  /// How far the body has been pulled down, in logical pixels.
  late final AnimationController _pull =
      AnimationController.unbounded(vsync: this, value: 0);

  late final _SheetScrollController _scroll = _SheetScrollController(
    pulled: () => _pull.value,
    onPull: (offset) => _pull.value = offset,
    onRelease: _release,
  );

  @override
  void dispose() {
    _scroll.dispose();
    _pull.dispose();
    super.dispose();
  }

  void _release(double velocity) {
    final dismiss = velocity > _dismissVelocity ||
        (_pull.value > _dismissDistance && velocity > -_dismissVelocity);
    if (dismiss && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
      return;
    }
    _pull.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final title = widget.title;
    final subtitle = widget.subtitle;
    final footer = widget.footer;
    return AnimatedBuilder(
      animation: _pull,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _pull.value),
        child: child,
      ),
      child: Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Outside the scroll view, so the modal route's own
              // drag-to-dismiss receives swipes that start here.
              if (widget.grabber) ...[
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
                    title,
                    textAlign: TextAlign.center,
                    style: LovyType.title2.copyWith(color: c.textPrimary),
                  ),
                if (subtitle != null) ...[
                  SizedBox(height: LovySpace.s2),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: LovyType.callout.copyWith(color: c.textSecondary),
                  ),
                ],
                SizedBox(height: LovySpace.s5),
              ],
              Flexible(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.child,
                      if (footer != null) ...[
                        SizedBox(height: LovySpace.s6),
                        footer,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hands drags to the sheet instead of the content while the content is at
/// its top and the finger moves down.
class _SheetScrollController extends ScrollController {
  _SheetScrollController({
    required this.pulled,
    required this.onPull,
    required this.onRelease,
  });

  final ValueGetter<double> pulled;
  final ValueChanged<double> onPull;

  /// Called with the finger's velocity, positive when moving down.
  final ValueChanged<double> onRelease;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) =>
      _SheetScrollPosition(
        sheet: this,
        physics: physics,
        context: context,
        oldPosition: oldPosition,
      );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final _SheetScrollController sheet;

  @override
  void applyUserOffset(double delta) {
    final pulled = sheet.pulled();
    final atTop = pixels <= minScrollExtent;
    if (pulled <= 0 && !(atTop && delta > 0)) {
      return super.applyUserOffset(delta);
    }
    final next = pulled + delta;
    sheet.onPull(math.max(0, next));
    // Back at rest with movement to spare: the content takes over.
    if (next < 0) super.applyUserOffset(next);
  }

  @override
  void goBallistic(double velocity) {
    if (sheet.pulled() > 0 && activity is DragScrollActivity) {
      super.goBallistic(0);
      sheet.onRelease(-velocity);
      return;
    }
    super.goBallistic(velocity);
  }
}
