import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../lovy_image.dart';

/// One cell of a [LovyCalendarCard].
///
/// * [today] renders the accent "+" cell.
/// * [icon] renders the day number under an accent icon — how a day
///   carrying a memory is marked.
/// * [imageSrc] renders a photo thumbnail.
/// * a null [day] renders the muted placeholder dot.
class LovyCalendarDay {
  const LovyCalendarDay({
    this.day,
    this.imageSrc,
    this.icon,
    this.today = false,
  });

  final int? day;
  final String? imageSrc;

  /// Marks the day as carrying a memory. Takes precedence over
  /// [imageSrc] so a month reads as a set of marks, not a photo collage.
  final IconData? icon;
  final bool today;
}

/// `.lk-cal` — month header over a 7-column grid of day cells.
class LovyCalendarCard extends StatelessWidget {
  const LovyCalendarCard({
    super.key,
    required this.month,
    required this.days,
    this.onSelectDay,
  });

  final String month;
  final List<LovyCalendarDay> days;
  final void Function(LovyCalendarDay day, int index)? onSelectDay;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(LovyRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: c.surface3,
            padding: EdgeInsets.all(LovySpace.s4),
            child: Text(
              month,
              style: LovyType.title3.copyWith(color: c.textPrimary),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(LovySpace.s4),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: days.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: LovySpace.s3,
                crossAxisSpacing: LovySpace.s3,
              ),
              itemBuilder: (context, i) => _Cell(
                day: days[i],
                onTap: onSelectDay == null
                    ? null
                    : () => onSelectDay!(days[i], i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.day, this.onTap});

  final LovyCalendarDay day;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = BorderRadius.circular(LovyRadius.sm);

    if (day.today) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.accentDim,
            borderRadius: radius,
            border: Border.all(color: c.accent, width: 2),
          ),
          child: Text(
            '+',
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: c.accent,
              height: 1,
            ),
          ),
        ),
      );
    }

    if (day.icon != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.accentDim,
            borderRadius: radius,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(day.icon, size: 13.sp, color: c.accent),
              if (day.day != null) ...[
                SizedBox(height: 1.h),
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                    height: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (day.imageSrc != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: radius,
          child: LovyImage(src: day.imageSrc!, fit: BoxFit.cover),
        ),
      );
    }

    if (day.day == null) {
      return Center(
        child: Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(color: c.surface3, shape: BoxShape.circle),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface2, borderRadius: radius),
    );
  }
}
