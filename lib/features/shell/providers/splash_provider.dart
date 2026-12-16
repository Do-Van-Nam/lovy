import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../auth/providers/session_provider.dart';
import '../../memories/providers/memories_provider.dart';
import 'couple_provider.dart';

/// What the splash screen is doing.
enum SplashStatus { idle, warming, ready, failed }

/// Drives the Flutter splash: restores the session, loads what the first
/// screen needs, and works out which screen that is.
class SplashNotifier extends StateNotifier<SplashStatus> {
  SplashNotifier(this._ref) : super(SplashStatus.idle);

  final Ref _ref;

  /// The mark stays up at least this long so it never flickers past on a
  /// warm start where the work below finishes in a frame or two.
  static const _minimumVisible = Duration(milliseconds: 900);

  /// Where the splash should go next, once [warmUp] reports ready.
  String destination = Routes.login;

  /// The error behind [SplashStatus.failed] (usually: offline).
  Object? error;

  Future<void> warmUp() async {
    if (state == SplashStatus.warming) return;
    state = SplashStatus.warming;
    error = null;

    final held = Future<void>.delayed(_minimumVisible);
    try {
      await _ref.read(sessionProvider.notifier).restore();
      destination = await landingRoute();
      await held;
      if (mounted) state = SplashStatus.ready;
    } catch (e) {
      error = e;
      await held;
      if (mounted) state = SplashStatus.failed;
    }
  }

  /// Loads the couple and memories of the signed-in user and returns the
  /// first screen to show: login, onboarding (no couple yet) or home.
  /// Also used right after signing in.
  Future<String> landingRoute() async {
    final session = _ref.read(sessionProvider);
    if (!session.isSignedIn) return Routes.login;
    if (!session.me!.hasCouple) return Routes.onboard;

    final couple = await _ref.read(coupleProvider.notifier).load();
    if (couple == null) return Routes.onboard;
    await _ref.read(memoriesProvider.notifier).load();
    return Routes.home;
  }
}

final splashProvider =
    StateNotifierProvider<SplashNotifier, SplashStatus>((ref) {
  return SplashNotifier(ref);
});
