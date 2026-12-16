import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../shared/widgets/ds/ds.dart';
import '../../../couple/presentation/join_couple_sheet.dart';

/// Step 1 — "Chào mừng tới Lovy". Reuses the splash mark so the hand-off
/// from the splash reads as one continuous screen.
///
/// A user whose partner already set Lovy up skips the form: they enter
/// the partner's invite code and land in the shared couple.
class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({super.key});

  Future<void> _joinWithCode(BuildContext context, WidgetRef ref) async {
    final joined = await JoinCoupleSheet.show(context, ref);
    if (joined == true && context.mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            SizedBox(height: LovySpace.s8),
            LovyButton(
              label: l10n.onboardHaveCode,
              variant: LovyButtonVariant.secondary,
              startIcon: const Icon(Icons.link_rounded),
              onPressed: () => _joinWithCode(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
