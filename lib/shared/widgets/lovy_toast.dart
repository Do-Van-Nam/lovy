import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/lovy_colors.dart';
import '../../core/theme/lovy_tokens.dart';

/// Floating pill snackbar used for short confirmations and errors.
///
/// It paints on the page's scaffold, so inside a bottom sheet (which
/// covers that scaffold) show errors inline instead.
void showLovyToast(BuildContext context, String text, {bool error = false}) {
  final c = context.c;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: LovyType.footnote.copyWith(
            color: error ? c.white : c.onAccent,
          ),
        ),
        backgroundColor: error ? c.danger : c.accent,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(LovySpace.s5, 0, LovySpace.s5, 100.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LovyRadius.pill),
        ),
      ),
    );
}
