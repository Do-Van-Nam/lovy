import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../memories/providers/memories_provider.dart';
import '../providers/couple_provider.dart';

/// Re-fetches the couple and memories when the app comes back to the
/// foreground, so whatever the partner did meanwhile (joined with the
/// invite code, added a memory, edited a profile) shows up.
class CoupleSync extends ConsumerStatefulWidget {
  const CoupleSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CoupleSync> createState() => _CoupleSyncState();
}

class _CoupleSyncState extends ConsumerState<CoupleSync> {
  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onResume: _sync);

  /// Skip resumes that follow each other closely (permission prompts,
  /// the image picker, share sheets…).
  static const _minInterval = Duration(seconds: 30);
  DateTime _last = DateTime.now();
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _sync() async {
    final now = DateTime.now();
    if (_running || now.difference(_last) < _minInterval) return;
    _running = true;
    _last = now;
    try {
      final couple = await ref.read(coupleProvider.notifier).load();
      if (!mounted) return;
      if (couple == null) {
        // The couple is gone (deleted from another device).
        context.go(Routes.onboard);
        return;
      }
      await ref.read(memoriesProvider.notifier).load();
    } catch (_) {
      // Offline: keep showing what is already loaded.
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
