import 'dart:ui';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/games_provider.dart';
import 'providers/sessions_provider.dart';
import 'providers/settings_provider.dart';
import 'data/auth_repository.dart';
import 'screens/splash_screen.dart';
import 'data/games_repository.dart';
import 'data/sessions_repository.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/storage_repository.dart';
import 'providers/storage_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError =
      FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final prefs = await SharedPreferences.getInstance();

  await Supabase.initialize(
    url: 'https://utgcebvgvccnwtwaostk.supabase.co',
    anonKey: 'sb_publishable_R9KNpkBrtTZ4dIWW_R-AVg_jKlTEGFr',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthRepository())),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => GamesProvider(FirestoreGamesRepository())..load()),
        ChangeNotifierProvider(create: (_) => SessionsProvider(FirestoreSessionsRepository())..load()),
        ChangeNotifierProvider(
          create: (_) => StorageProvider(SupabaseStorageRepository(), AuthRepository()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoardGame Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      home: const SplashScreen(),
    );
  }
}