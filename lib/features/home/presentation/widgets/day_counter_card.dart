import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/couple.dart';

/// The accent card at the head of the home coverflow: the day count
/// since the couple's start date, plus the next-anniversary badge.
class DayCounterCard extends StatelessWidget {
  const DayCounterCard({
    super.key,
    required this.couple,
    required this.now,
    this.onTap,
  });

  final Couple couple;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final label = couple.counterLabel.isEmpty
        ? l10n.homeCounterLabel
        : couple.counterLabel;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: c.accent,
          borderRadius: BorderRadius.circular(LovyRadius.card),
          boxShadow: c.shadowFloat,
        ),
        padding: EdgeInsets.symmetric(horizontal: LovySpace.s4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: LovyType.family,
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.16 * 13.sp,
                color: c.onAccent.withValues(alpha: 0.85),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              LovyFormat.count(couple.daysTogether(now)),
              style: LovyType.counter.copyWith(color: c.onAccent),
            ),
            SizedBox(height: 6.h),
            Text(
              l10n.homeCounterSince(LovyFormat.date(couple.since)),
              style: TextStyle(
                fontFamily: LovyType.family,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: c.onAccent.withValues(alpha: 0.92),
              ),
            ),
            SizedBox(height: 14.h),
            // The pill hugs its label and keeps it on one line, scaling
            // the text down on longer translations rather than wrapping.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 9.h,
                ),
                decoration: BoxDecoration(
                  color: c.onAccent.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(LovyRadius.pill),
                ),
                child: Text(
                  l10n.homeMilestone(
                    couple.nextAnniversaryYears(now),
                    couple.daysToAnniversary(now),
                  ),
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: LovyType.family,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: c.onAccent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
