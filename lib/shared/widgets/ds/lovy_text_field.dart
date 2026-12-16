import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-field__box` heights: `sm` 48px, `md` 60px.
enum LovyFieldSize { sm, md }

/// Pill text field with an optional floating label — port of the
/// Locket `TextField`.
class LovyTextField extends StatelessWidget {
  const LovyTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.startIcon,
    this.endAdornment,
    this.error,
    this.size = LovyFieldSize.md,
    this.maxLines = 1,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final Widget? startIcon;
  final Widget? endAdornment;
  final String? error;
  final LovyFieldSize size;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final single = maxLines == 1;
    final height = size == LovyFieldSize.sm ? 48.h : 60.h;
    final padH = size == LovyFieldSize.sm ? LovySpace.s4 : LovySpace.s5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: LovyType.caption.copyWith(color: c.textSecondary),
          ),
          SizedBox(height: LovySpace.s2),
        ],
        Container(
          height: single ? height : null,
          constraints: single ? null : BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(
            horizontal: padH,
            vertical: single ? 0 : LovySpace.s3,
          ),
          decoration: BoxDecoration(
            color: c.surface3,
            borderRadius: BorderRadius.circular(
              single ? LovyRadius.pill : LovyRadius.xl,
            ),
            border: error != null
                ? Border.all(color: c.danger, width: 1.5)
                : null,
          ),
          child: Row(
            crossAxisAlignment:
                single ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              if (startIcon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: c.textSecondary, size: 20.sp),
                  child: startIcon!,
                ),
                SizedBox(width: LovySpace.s3),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  readOnly: readOnly,
                  onTap: onTap,
                  maxLines: maxLines,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  autofillHints: autofillHints,
                  textCapitalization: textCapitalization,
                  textInputAction: textInputAction,
                  onSubmitted: onSubmitted,
                  autocorrect: !obscureText,
                  enableSuggestions: !obscureText,
                  cursorColor: c.accent,
                  style: LovyType.callout.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hintText,
                    hintStyle:
                        LovyType.callout.copyWith(color: c.textTertiary),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (endAdornment != null) ...[
                SizedBox(width: LovySpace.s3),
                endAdornment!,
              ],
            ],
          ),
        ),
        if (error != null) ...[
          SizedBox(height: LovySpace.s2),
          Text(error!, style: LovyType.caption.copyWith(color: c.danger)),
        ],
      ],
    );
  }
}
