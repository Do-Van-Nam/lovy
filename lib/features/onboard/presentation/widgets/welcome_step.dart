import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';

/// Step 1 — "Chào mừng tới Lovy". Reuses the splash mark so the hand-off
/// from the splash reads as one continuous screen.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: LovySpace.bodyH),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112.w,
              height: 112.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(LovyRadius.xl),
                boxShadow: c.glowAccent,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset('assets/splash_icon.png', fit: BoxFit.cover),
            ),
            SizedBox(height: LovySpace.s8),
            Text(
              l10n.onboardWelcomeTitle,
              textAlign: TextAlign.center,
              style: LovyType.title1.copyWith(color: c.textPrimary),
            ),
            SizedBox(height: LovySpace.s3),
            Text(
              l10n.onboardWelcomeBody,
              textAlign: TextAlign.center,
              style: LovyType.body.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
