import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// One destination of a [LovyTabBar].
///
/// Give it either an [icon] from a font or an [asset] SVG path. The SVG is
/// tinted with the same color a font icon would take, so the two can be
/// mixed freely.
class LovyTabItem<T> {
  const LovyTabItem({
    required this.id,
    this.icon,
    this.asset,
    this.label,
    this.badge = false,
  }) : assert(
         icon != null || asset != null,
         'A tab needs either an icon or an asset',
       );

  final T id;
  final IconData? icon;
  final String? asset;
  final String? label;
  final bool badge;
}

/// `.lk-tabbar` — the floating pill navigation used at the bottom of
/// every screen.
///
/// The active pill is a single layer behind the row of icons rather than a
/// background on each button, so switching tabs slides it across instead of
/// cross-fading two separate pills.
class LovyTabBar<T> extends StatelessWidget {
  const LovyTabBar({
    super.key,
    required this.items,
    required this.value,
    this.onChanged,
  });

  final List<LovyTabItem<T>> items;
  final T value;
  final ValueChanged<T>? onChanged;

  /// Size of one destination, matching the design's 68×52 hit area.
  static double get _slotWidth => 68.w;
  static double get _slotHeight => 52.h;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final index = items.indexWhere((item) => item.id == value);
    final gap = LovySpace.s1 / 2;

    return Container(
      padding: EdgeInsets.all(LovySpace.s1),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(LovyRadius.pill),
        boxShadow: c.shadowFloat,
      ),
      child: SizedBox(
        width: items.length * (_slotWidth + gap * 2),
        height: _slotHeight + gap * 2,
        child: Stack(
          children: [
            // The sliding indicator. `-1` keeps it off screen when the
            // current location matches no destination.
            if (index >= 0)
              AnimatedPositioned(
                duration: LovyMotion.base,
                curve: LovyMotion.ease,
                left: index * (_slotWidth + gap * 2) + gap,
                top: gap,
                width: _slotWidth,
                height: _slotHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface4,
                    borderRadius: BorderRadius.circular(LovyRadius.pill),
                  ),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  _TabButton<T>(
                    item: item,
                    active: item.id == value,
                    width: _slotWidth,
                    height: _slotHeight,
                    margin: gap,
                    onTap: onChanged == null ? null : () => onChanged!(item.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton<T> extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.active,
    required this.width,
    required this.height,
    required this.margin,
    this.onTap,
  });

  final LovyTabItem<T> item;
  final bool active;
  final double width;
  final double height;
  final double margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width + margin * 2,
        height: height + margin * 2,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Tweens the color rather than swapping icons, so the glyph
            // darkens in step with the pill sliding under it.
            TweenAnimationBuilder<Color?>(
              duration: LovyMotion.base,
              curve: LovyMotion.ease,
              tween: ColorTween(end: active ? c.textPrimary : c.textSecondary),
              builder: (context, color, _) {
                final tint = color ?? c.textSecondary;
                final asset = item.asset;
                if (asset == null) {
                  return Icon(item.icon, size: 24.sp, color: tint);
                }
                // Height only: none of the icon set's viewBoxes are square
                // (21×18, 21×21, 19×15), so pinning both axes would
                // stretch them.
                return SvgPicture.asset(
                  asset,
                  height: 24.sp,
                  colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
                );
              },
            ),
            if (item.badge)
              Positioned(
                top: height / 2 - 16.h,
                right: width / 2 - 16.w,
                child: Container(
                  width: 9.w,
                  height: 9.w,
                  decoration: BoxDecoration(
                    color: c.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
