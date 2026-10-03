import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/language/generated/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/lovy_theme.dart';
import 'features/shell/providers/app_providers.dart';

/// Root of the Lovy app: applies the design tokens, the persisted
/// theme/locale and the router.
class LovyApp extends ConsumerWidget {
  const LovyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    return ScreenUtilInit(
      // The design document draws every frame at 390×844 (iPhone 14).
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (_, __) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: themeMode == ThemeMode.dark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
              ),
        child: MaterialApp.router(
          title: 'Lovy',
          debugShowCheckedModeBanner: false,
          theme: LovyTheme.light(),
          darkTheme: LovyTheme.dark(),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: L.supportedLocales,
          localizationsDelegates: const [
            L.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    );
  }
}
