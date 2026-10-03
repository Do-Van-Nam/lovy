import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/camera/presentation/camera_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/memories/presentation/memories_screen.dart';
import '../../features/memory/presentation/memory_detail_screen.dart';
import '../../features/memory/presentation/memory_form_screen.dart';
import '../../features/onboard/presentation/onboard_screen.dart';
import '../../features/shell/presentation/lovy_shell.dart';
import '../../features/shell/presentation/splash_screen.dart';

/// Route paths and names.
abstract final class Routes {
  static const splash = '/splash';
  static const onboard = '/onboard';
  static const home = '/';
  static const camera = '/camera';
  static const memories = '/memories';

  static const memoryDetail = 'memory';
  static const memoryDetailPath = '/memory/:id';
  static String memoryDetailOf(String id) => '/memory/$id';

  static const memoryCreate = 'memory-create';
  static const memoryCreatePath = '/memory/new';

  static const memoryEdit = 'memory-edit';
  static const memoryEditPath = '/memory/:id/edit';
  static String memoryEditOf(String id) => '/memory/$id/edit';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    routes: [
      // Sits outside the shell: no tab bar while the mark is up.
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      // First run only; the splash routes here until onboarding is done.
      GoRoute(
        path: Routes.onboard,
        builder: (context, state) => const OnboardScreen(),
      ),
      // The three tab destinations live inside the shell so the floating
      // tab bar stays put while they cross-fade.
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) => LovyShell(child: child),
        routes: [
          GoRoute(
            path: Routes.camera,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CameraScreen()),
          ),
          GoRoute(
            path: Routes.home,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: Routes.memories,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MemoriesScreen()),
          ),
        ],
      ),
      GoRoute(
        path: Routes.memoryCreatePath,
        name: Routes.memoryCreate,
        // `extra` carries photos handed over by the camera tab.
        builder: (context, state) =>
            MemoryFormScreen(initialPhotos: state.extra as List<String>?),
      ),
      GoRoute(
        path: Routes.memoryDetailPath,
        name: Routes.memoryDetail,
        builder: (context, state) =>
            MemoryDetailScreen(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            name: Routes.memoryEdit,
            builder: (context, state) =>
                MemoryFormScreen(id: state.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
});
