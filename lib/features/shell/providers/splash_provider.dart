import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../memories/providers/memories_provider.dart';
import 'couple_provider.dart';

/// What the splash screen is doing.
enum SplashStatus { idle, warming, ready }

/// Drives the Flutter splash: builds the state the first frame of the shell
/// needs, then reports [SplashStatus.ready] so the router can move on.
class SplashNotifier extends StateNotifier<SplashStatus> {
  SplashNotifier(this._ref) : super(SplashStatus.idle);

  final Ref _ref;

  /// The mark stays up at least this long so it never flickers past on a
  /// warm start where the work below finishes in a frame or two.
  static const _minimumVisible = Duration(milliseconds: 900);

  Future<void> warmUp() async {
    if (state == SplashStatus.ready) return;
    state = SplashStatus.warming;

    final held = Future<void>.delayed(_minimumVisible);

    // Reading the persisted state here means the first shell frame paints
    // the real couple/memories instead of an empty scaffold.
    _ref.read(lovyRepositoryProvider);
    _ref.read(coupleProvider);
    _ref.read(memoriesProvider);

    await held;
    state = SplashStatus.ready;
  }
}

final splashProvider =
    StateNotifierProvider<SplashNotifier, SplashStatus>((ref) {
  return SplashNotifier(ref);
});
