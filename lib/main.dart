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
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _hasSeenSplash = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkSplashStatus();
    _updateOnlineStatus(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _updateOnlineStatus(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _updateOnlineStatus(true);
    } else {
      _updateOnlineStatus(false);
    }
  }

  void _updateOnlineStatus(bool isOnline) {
    // We need to check if user is logged in before updating status
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      ref.read(chatServiceProvider).updateUserOnlineStatus(isOnline);
    }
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
        theme: ThemeData(
          textTheme: GoogleFonts.manropeTextTheme(),
          fontFamily: GoogleFonts.manrope().fontFamily,
        ),
        darkTheme: ThemeData.dark(),
        themeMode: themeMode,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (!_hasSeenSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          textTheme: GoogleFonts.manropeTextTheme(),
          fontFamily: GoogleFonts.manrope().fontFamily,
        ),
        darkTheme: ThemeData.dark(),
        themeMode: themeMode,
        home: SplashScreen(onFinished: _onSplashFinished),
      );
    }

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.manropeTextTheme(),
        fontFamily: GoogleFonts.manrope().fontFamily,
      ),
      darkTheme: ThemeData.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
