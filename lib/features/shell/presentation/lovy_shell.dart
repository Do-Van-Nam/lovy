import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../providers/app_providers.dart';

/// The three tab destinations.
enum LovyTab { camera, home, memories }

/// Chrome shared by the tab destinations: the app background plus the
/// floating pill tab bar, which clears the system's bottom inset.
class LovyShell extends ConsumerWidget {
  const LovyShell({super.key, required this.child});

  final Widget child;

  /// Gap the design leaves between the tab bar and the bottom edge.
  static double get _barInset => 26.h;

  /// Height of the tab bar itself (68×52 slots plus the pill's padding).
  static double get _barHeight => 52.h + LovySpace.s1 * 3;

  /// How much room a scrolling tab destination has to leave at its bottom
  /// so its last item clears the floating bar. Screens add their own
  /// breathing room on top of this.
  static double clearanceOf(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom + _barInset + _barHeight;

  static LovyTab _tabOf(String location) {
    if (location.startsWith(Routes.camera)) return LovyTab.camera;
    if (location.startsWith(Routes.memories)) return LovyTab.memories;
    return LovyTab.home;
  }

  static String _pathOf(LovyTab tab) => switch (tab) {
        LovyTab.camera => Routes.camera,
        LovyTab.home => Routes.home,
        LovyTab.memories => Routes.memories,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final location = GoRouterState.of(context).uri.path;
    final current = _tabOf(location);

    // A sheet on top of the shell should cover the tab bar, but the bar
    // lives inside the shell's own body — so fade it out while one is up.
    final covered = ref.watch(sheetOpenProvider);

    return Scaffold(
      backgroundColor: c.bg,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            left: 0,
            right: 0,
            // Sits 26px above whatever the system reserves at the bottom —
            // the home indicator on a gesture phone, nothing on a button
            // one — instead of a fixed offset that the indicator overlaps.
            bottom: MediaQuery.viewPaddingOf(context).bottom + _barInset,
            child: IgnorePointer(
              ignoring: covered,
              child: AnimatedOpacity(
                opacity: covered ? 0 : 1,
                duration: LovyMotion.fast,
                child: Center(
                  child: LovyTabBar<LovyTab>(
                    value: current,
                    onChanged: (tab) {
                      if (tab == current) return;
                      context.go(_pathOf(tab));
                    },
                    items: const [
                      LovyTabItem(
                        id: LovyTab.camera,
                        asset: 'assets/icons/ic_nav_camera.svg',
                      ),
                      LovyTabItem(
                        id: LovyTab.home,
                        asset: 'assets/icons/ic_nav_home.svg',
                      ),
                      LovyTabItem(
                        id: LovyTab.memories,
                        asset: 'assets/icons/ic_nav_memories.svg',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
