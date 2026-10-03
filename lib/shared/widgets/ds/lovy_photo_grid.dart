import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../lovy_image.dart';

/// One tile of a [LovyPhotoGrid].
class LovyPhotoItem {
  const LovyPhotoItem({required this.id, required this.src});

  final String id;

  /// Asset path (`assets/...`) or an absolute file path.
  final String src;
}

/// `.lk-photos` — a 3px-gutter grid of 3:4 photo tiles with optional
/// multi-select checkmarks.
class LovyPhotoGrid extends StatelessWidget {
  const LovyPhotoGrid({
    super.key,
    required this.items,
    this.columns = 3,
    this.selected = const <String>{},
    this.onToggle,
    this.onOpen,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
  });

  final List<LovyPhotoItem> items;
  final int columns;
  final Set<String> selected;

  /// When set, tiles show a selection checkmark and tapping toggles it.
  final ValueChanged<String>? onToggle;

  /// Tapping a tile when not in selection mode.
  final ValueChanged<LovyPhotoItem>? onOpen;
  final bool shrinkWrap;
  final ScrollPhysics physics;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        childAspectRatio: 3 / 4,
      ),
      itemBuilder: (context, i) {
        final item = items[i];
        final isSelected = selected.contains(item.id);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (onToggle != null) {
              onToggle!(item.id);
            } else {
              onOpen?.call(item);
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: c.surface2,
                child: Opacity(
                  opacity: isSelected ? 0.7 : 1,
                  child: LovyImage(src: item.src, fit: BoxFit.cover),
                ),
              ),
              if (onToggle != null)
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: Container(
                    width: 26.w,
                    height: 26.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? c.accent : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? c.accent : c.white,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Icon(Icons.check_rounded,
                            size: 16.sp, color: c.onAccent)
                        : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
