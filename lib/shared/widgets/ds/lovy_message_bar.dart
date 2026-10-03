import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import 'press_scale.dart';

/// `.lk-msgbar` — the message input with quick emoji reactions shown on
/// the home screen.
class LovyMessageBar extends StatelessWidget {
  const LovyMessageBar({
    super.key,
    required this.hintText,
    this.controller,
    this.reactions = const [],
    this.onReact,
    this.onSubmitted,
  });

  final String hintText;
  final TextEditingController? controller;
  final List<String> reactions;
  final ValueChanged<String>? onReact;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: EdgeInsets.fromLTRB(
        LovySpace.s5,
        LovySpace.s2,
        LovySpace.s3,
        LovySpace.s2,
      ),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(LovyRadius.pill),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 44.h,
              child: TextField(
                controller: controller,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.send,
                cursorColor: c.accent,
                style: LovyType.callout.copyWith(color: c.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: hintText,
                  hintStyle:
                      LovyType.callout.copyWith(color: c.textSecondary),
                  contentPadding: EdgeInsets.symmetric(vertical: 11.h),
                ),
              ),
            ),
          ),
          for (final emoji in reactions) ...[
            SizedBox(width: LovySpace.s3),
            PressScale(
              scale: 0.82,
              onTap: onReact == null ? null : () => onReact!(emoji),
              child: Text(emoji, style: TextStyle(fontSize: 26.sp)),
            ),
          ],
        ],
      ),
    );
  }
}
