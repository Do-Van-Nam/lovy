import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/ds/ds.dart';
import '../../providers/onboard_provider.dart';
import 'step_heading.dart';

/// Step 2 — the day the relationship started, which the home counter
/// counts from. Previews the resulting day count once picked.
class SinceStep extends ConsumerWidget {
  const SinceStep({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(onboardProvider).since ?? now,
      firstDate: DateTime(1970),
      lastDate: now,
    );
    if (picked != null) ref.read(onboardProvider.notifier).setSince(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l10n = context.l10n;
    final since = ref.watch(onboardProvider.select((d) => d.since));

    final now = DateTime.now();
    final days = since == null
        ? null
        : DateTime(
            now.year,
            now.month,
            now.day,
          ).difference(DateTime(since.year, since.month, since.day)).inDays;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        LovySpace.bodyH,
        LovySpace.s6,
        LovySpace.bodyH,
        LovySpace.s4,
      ),
      children: [
        StepHeading(
          title: l10n.onboardSinceTitle,
          body: l10n.onboardSinceBody,
        ),
        SizedBox(height: LovySpace.s8),
        LovyCard(
          padded: true,
          onTap: () => _pick(context, ref),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: LovySpace.s6),
            child: Column(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 36.sp,
                  color: c.accent,
                ),
                SizedBox(height: LovySpace.s3),
                Text(
                  since == null ? l10n.onboardSincePick : LovyFormat.date(since),
                  style: LovyType.title1.copyWith(
                    color: since == null ? c.textTertiary : c.textPrimary,
                  ),
                ),
                if (days != null) ...[
                  SizedBox(height: LovySpace.s2),
                  Text(
                    l10n.onboardSinceDays(LovyFormat.count(days)),
                    style: LovyType.callout.copyWith(color: c.accent),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
