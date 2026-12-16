import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/session_provider.dart';
import '../../features/camera/presentation/camera_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/memories/presentation/memories_screen.dart';
import '../../features/memory/presentation/memory_detail_screen.dart';
import '../../features/memory/presentation/memory_form_screen.dart';
import '../../features/onboard/presentation/onboard_screen.dart';
import '../../features/shell/presentation/couple_sync.dart';
import '../../features/shell/presentation/lovy_shell.dart';
import '../../features/shell/presentation/splash_screen.dart';

/// Route paths and names.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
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
  // Re-run the redirect whenever the user signs in or out (including a
  // session the server refused to renew).
  final sessionStatus = ValueNotifier(ref.read(sessionProvider).status);
  ref.listen(
    sessionProvider.select((s) => s.status),
    (_, next) => sessionStatus.value = next,
  );
  ref.onDispose(sessionStatus.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: sessionStatus,
    redirect: (context, state) {
      final signedOut = sessionStatus.value == SessionStatus.signedOut;
      final loc = state.matchedLocation;
      if (signedOut && loc != Routes.login && loc != Routes.splash) {
        return Routes.login;
      }
      return null;
    },
    routes: [
      // Sits outside the shell: no tab bar while the mark is up.
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      // Until the user has a couple (created or joined) the splash routes
      // here.
      GoRoute(
        path: Routes.onboard,
        builder: (context, state) => const OnboardScreen(),
      ),
      // The three tab destinations live inside the shell so the floating
      // tab bar stays put while they cross-fade.
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) =>
            LovyShell(child: CoupleSync(child: child)),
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
