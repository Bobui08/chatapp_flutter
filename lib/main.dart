import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/firebase_options.dart';
import 'package:chatapp_flutter/common/services/supabase_service.dart';
import 'package:chatapp_flutter/common/ui/widgets/splash-screen.dart';
import 'package:chatapp_flutter/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseService.initialize();
  
  // Request permissions for camera and microphone
  await requestPermission();
  
  runApp(const ProviderScope(child: MyApp()));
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
    if (_isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          textTheme: GoogleFonts.manropeTextTheme(),
          fontFamily: GoogleFonts.manrope().fontFamily,
        ),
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
        home: SplashScreen(onFinished: _onSplashFinished),
      );
    }

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.manropeTextTheme(),
        fontFamily: GoogleFonts.manrope().fontFamily,
      ),
      routerConfig: router,
    );
  }
}
