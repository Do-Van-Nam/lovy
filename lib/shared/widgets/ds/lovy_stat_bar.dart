import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// One entry of a [LovyStatBar].
class LovyStat {
  const LovyStat({this.icon, required this.value, this.label});

  /// Emoji shown before the value, e.g. `📸`.
  final String? icon;
  final String value;
  final String? label;
}

/// `.lk-statbar` — a pill holding a few icon + value + label triplets.
class LovyStatBar extends StatelessWidget {
  const LovyStatBar({super.key, required this.items});

  final List<LovyStat> items;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: LovySpace.s5,
        vertical: LovySpace.s3,
      ),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(LovyRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) ...[
              SizedBox(width: LovySpace.s4),
              Container(width: 1, height: 20.h, color: c.surface4),
              SizedBox(width: LovySpace.s4),
            ],
            if (items[i].icon != null) ...[
              Text(items[i].icon!, style: TextStyle(fontSize: 17.sp)),
              SizedBox(width: LovySpace.s2),
            ],
            Text(
              items[i].value,
              style: LovyType.callout.copyWith(
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            if (items[i].label != null) ...[
              SizedBox(width: LovySpace.s2),
              Text(
                items[i].label!,
                style: LovyType.callout.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
