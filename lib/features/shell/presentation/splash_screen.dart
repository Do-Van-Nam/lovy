import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/language/generated/app_localizations.dart';
import '../providers/couple_provider.dart';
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
    await ref.read(splashProvider.notifier).warmUp();
    if (!mounted) return;
    final onboarded = ref.read(lovyRepositoryProvider).isOnboarded;
    context.go(onboarded ? Routes.home : Routes.onboard);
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
