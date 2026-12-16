import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/network/error_messages.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../shared/widgets/lovy_toast.dart';
import '../providers/onboard_provider.dart';
import 'widgets/couple_step.dart';
import 'widgets/since_step.dart';
import 'widgets/welcome_step.dart';

/// First-run flow: welcome → the day it all started → who the two are.
/// Shown once, then the splash goes straight to home.
class OnboardScreen extends ConsumerStatefulWidget {
  const OnboardScreen({super.key});

  @override
  ConsumerState<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends ConsumerState<OnboardScreen> {
  static const _stepCount = 3;

  final PageController _pages = PageController();
  int _step = 0;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    _pages.animateToPage(
      step,
      duration: LovyMotion.slow,
      curve: LovyMotion.ease,
    );
  }

  Future<void> _next() async {
    if (_step < _stepCount - 1) {
      _goTo(_step + 1);
      return;
    }

    final draft = ref.read(onboardProvider);
    if (!draft.isComplete) {
      setState(() => _showErrors = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref.read(onboardProvider.notifier).finish();
      if (mounted) context.go(Routes.home);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showLovyToast(context, errorMessage(context.l10n, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final draft = ref.watch(onboardProvider);

    final label = switch (_step) {
      0 => l10n.onboardStart,
      1 => l10n.onboardNext,
      _ => l10n.onboardFinish,
    };
    final canContinue = !_saving && (_step != 1 || draft.since != null);
    final incomplete =
        _step == _stepCount - 1 && _showErrors && !draft.isComplete;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  LovySpace.bodyH,
                  LovySpace.s2,
                  LovySpace.bodyH,
                  0,
                ),
                child: SizedBox(
                  height: 40.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_step > 0)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: LovyIconButton(
                            icon: const Icon(Icons.chevron_left_rounded),
                            size: LovyIconButtonSize.sm,
                            tooltip: l10n.commonBack,
                            onPressed: _saving
                                ? null
                                : () => _goTo(_step - 1),
                          ),
                        ),
                      _StepDots(count: _stepCount, current: _step),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  // Steps advance only through the button, which validates.
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    const WelcomeStep(),
                    const SinceStep(),
                    CoupleStep(showErrors: _showErrors),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  LovySpace.bodyH,
                  LovySpace.s3,
                  LovySpace.bodyH,
                  LovySpace.s4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (incomplete) ...[
                      Text(
                        l10n.onboardCoupleIncomplete,
                        textAlign: TextAlign.center,
                        style: LovyType.footnote.copyWith(color: c.danger),
                      ),
                      SizedBox(height: LovySpace.s3),
                    ],
                    LovyButton(
                      label: label,
                      size: LovyButtonSize.lg,
                      block: true,
                      loading: _saving,
                      onPressed: canContinue ? _next : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Progress dots; the current step stretches into a pill.
class _StepDots extends StatelessWidget {
  const _StepDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: LovyMotion.base,
            curve: LovyMotion.ease,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: i == current ? 20.w : 6.w,
            height: 6.w,
            decoration: BoxDecoration(
              color: i <= current ? c.accent : c.surface3,
              borderRadius: BorderRadius.circular(LovyRadius.pill),
            ),
          ),
      ],
    );
  }
}
