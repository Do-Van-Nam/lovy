import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-empty` — centred icon, title, description and optional action.
class LovyEmptyState extends StatelessWidget {
  const LovyEmptyState({
    super.key,
    required this.title,
    this.icon,
    this.description,
    this.action,
  });

  final String title;
  final IconData? icon;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: LovySpace.s6,
        vertical: LovySpace.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 48.sp, color: c.surface4),
            SizedBox(height: LovySpace.s1),
          ],
          SizedBox(height: LovySpace.s3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: LovyType.title3.copyWith(color: c.textPrimary),
          ),
          if (description != null) ...[
            SizedBox(height: LovySpace.s3),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: LovyType.callout.copyWith(color: c.textSecondary),
            ),
          ],
          if (action != null) ...[
            SizedBox(height: LovySpace.s4),
            action!,
          ],
        ],
      ),
    );
  }
}
