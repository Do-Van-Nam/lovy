import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/shell/providers/app_providers.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  // Hold the native splash over the startup work below, then hand off to
  // the Flutter SplashScreen, which paints the same mark on the same
  // background — so the seam is invisible.
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Native config (google-services.json / GoogleService-Info.plist) of
  // the Firebase project the API verifies ID tokens against.
  await Firebase.initializeApp();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const LovyApp(),
    ),
  );

  FlutterNativeSplash.remove();
}
