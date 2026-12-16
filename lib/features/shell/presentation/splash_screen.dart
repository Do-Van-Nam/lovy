import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/language/generated/app_localizations.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../providers/splash_provider.dart';

/// Flutter-side splash. The native splash (flutter_native_splash) paints the
/// same icon on the same background, so this screen picks the frame up with
/// no flash and animates the mark in before handing over to the shell.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: LovyMotion.slow,
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: LovyMotion.ease,
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 0.86,
    end: 1,
  ).animate(_fade);

  @override
  void initState() {
    super.initState();
    // Warm-up runs off the first frame so the animation above is never
    // starved by the work it is covering.
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final splash = ref.read(splashProvider.notifier);
    await splash.warmUp();
    if (!mounted || ref.read(splashProvider) != SplashStatus.ready) return;
    context.go(splash.destination);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = L.of(context);
    final status = ref.watch(splashProvider);
    final failure = ref.read(splashProvider.notifier).error;

    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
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
                  child: Image.asset(
                    'assets/splash_icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: LovySpace.s6),
                Text(
                  l.appName,
                  style: LovyType.title1.copyWith(color: c.textPrimary),
                ),
                // Offline at launch: say so and let the user retry rather
                // than signing them out.
                AnimatedSwitcher(
                  duration: LovyMotion.base,
                  child: status == SplashStatus.failed
                      ? Padding(
                          padding: EdgeInsets.fromLTRB(
                            LovySpace.bodyH,
                            LovySpace.s6,
                            LovySpace.bodyH,
                            0,
                          ),
                          child: Column(
                            children: [
                              Text(
                                errorMessage(context.l10n, failure ?? ''),
                                textAlign: TextAlign.center,
                                style: LovyType.callout
                                    .copyWith(color: c.textSecondary),
                              ),
                              SizedBox(height: LovySpace.s4),
                              LovyButton(
                                label: context.l10n.commonRetry,
                                variant: LovyButtonVariant.secondary,
                                onPressed: _boot,
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
