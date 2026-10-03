import 'package:flutter/material.dart';

import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';

/// Title and one-line explanation at the top of an onboarding step.
class StepHeading extends StatelessWidget {
  const StepHeading({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: LovyType.title1.copyWith(color: c.textPrimary)),
        SizedBox(height: LovySpace.s2),
        Text(body, style: LovyType.body.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
