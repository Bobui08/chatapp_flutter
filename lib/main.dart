import 'package:chatapp_flutter/core/firebase/firebase_options.dart';
import 'package:chatapp_flutter/core/services/supabase_service.dart';
import 'package:chatapp_flutter/features/onboarding/onboarding-screen.dart';
import 'package:chatapp_flutter/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatapp_flutter/core/providers/theme_provider.dart';
import 'package:chatapp_flutter/features/auth/providers/app_state_provider.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/core/services/notification_service.dart';
import 'package:chatapp_flutter/core/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint(
      'Firebase initialization error (safe to ignore if duplicate): $e',
    );
  }

  await SupabaseService.initialize();

  // Initialize Shared Preferences
  final prefs = await SharedPreferences.getInstance();
  final sharedPrefs = LocalStorageService(prefs);

  // Request permissions for camera and microphone
  await requestPermission();

  runApp(
    ProviderScope(
      overrides: [localStorageServiceProvider.overrideWithValue(sharedPrefs)],
      child: const MyApp(),
    ),
  );
}

Future<void> requestPermission() async {
  await [
    Permission.camera,
    Permission.microphone,
    Permission.notification,
  ].request();
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

// biến sau này sẽ xóa đi (h để test mỗi lần khi chạy app)
const bool devAlwaysShowSplash = false;

class _MyAppState extends ConsumerState<MyApp> {
  bool _isLoading = true;
  bool _hasSeenSplash = false;

  @override
  void initState() {
    super.initState();
    _checkSplashStatus();
    ref.read(notificationServiceProvider).initialize();
  }

  Future<void> _checkSplashStatus() async {
    final prefs = await SharedPreferences.getInstance();

    if (devAlwaysShowSplash) {
      // đảm bảo key đã lưu trước đó bị xóa để splash luôn xuất hiện
      await prefs.remove('hasSeenSplash');
      setState(() {
        _hasSeenSplash = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _hasSeenSplash = prefs.getBool('hasSeenSplash') ?? false;
      _isLoading = false;
    });
  }

  void _onSplashFinished() async {
    if (!devAlwaysShowSplash) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasSeenSplash', true); // lưu khi muốn 1 lần
    }

    setState(() {
      _hasSeenSplash = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeNotifierProvider);

    if (_isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.manropeTextTheme(
            AppTheme.lightTheme.textTheme,
          ),
        ),
        darkTheme: AppTheme.darkTheme.copyWith(
          textTheme: GoogleFonts.manropeTextTheme(AppTheme.darkTheme.textTheme),
        ),
        themeMode: themeMode,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (!_hasSeenSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.manropeTextTheme(
            AppTheme.lightTheme.textTheme,
          ),
        ),
        darkTheme: AppTheme.darkTheme.copyWith(
          textTheme: GoogleFonts.manropeTextTheme(AppTheme.darkTheme.textTheme),
        ),
        themeMode: themeMode,
        home: SplashScreen(onFinished: _onSplashFinished),
      );
    }

    if (Firebase.apps.isNotEmpty) {
      ref.watch(appStateProvider);
    }

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme.copyWith(
        textTheme: GoogleFonts.manropeTextTheme(AppTheme.lightTheme.textTheme),
      ),
      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: GoogleFonts.manropeTextTheme(AppTheme.darkTheme.textTheme),
      ),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
