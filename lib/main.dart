import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/auth/ui/login_screen.dart';
import 'package:chatapp_flutter/features/auth/ui/state/auth_wrapper.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/firebase_options.dart';
import 'package:chatapp_flutter/common/services/supabase_service.dart';
import 'package:chatapp_flutter/common/secret/secret.dart';
import 'package:chatapp_flutter/common/ui/widgets/splash-screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

/// 1.1.1 define a navigator key
final navigatorKey = GlobalKey<NavigatorState>();

/// Global variable to track call duration
int _currentCallDuration = 0;
String _currentChatId = '';
bool _isVideoCall = false;

/// Function to set current chat ID and type before starting a call
void setCurrentChatId(String chatId, {bool isVideo = false}) {
  _currentChatId = chatId;
  _currentCallDuration = 0; // Reset duration
  _isVideoCall = isVideo;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseService.initialize();
  // request permission before initialized zego
  await requestPermission();
  final user = FirebaseAuth.instance.currentUser;
  final String userId = user?.uid ?? '000';
  final String userName = user?.displayName ?? 'Guest';

  /// 1.1.2: set navigator key to ZegoUIKitPrebuiltCallInvitationService
  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);
  await ZegoUIKitPrebuiltCallInvitationService()
      .init(
        appID: ZegoConfig.appID,
        appSign: ZegoConfig.appSign,
        userID: userId,
        userName: userName,
        plugins: [ZegoUIKitSignalingPlugin()],
        invitationEvents: ZegoUIKitPrebuiltCallInvitationEvents(
          onOutgoingCallCancelButtonPressed: () async {
            // Save call history when user cancels the call
            if (_currentChatId.isNotEmpty) {
              try {
                final chatService = ChatService();
                await chatService.addCallHistory(
                  chatId: _currentChatId,
                  isVideoCall: _isVideoCall,
                  callStatus: 'cancelled',
                  duration: 0,
                );
              } catch (e) {
                // Error saving cancelled call history
              }
            }
            // Reset
            _currentCallDuration = 0;
            _currentChatId = '';
            _isVideoCall = false;
          },
          onIncomingCallDeclineButtonPressed: () async {
            // Optionally save declined call history
          },
          onIncomingCallTimeout: (String callID, ZegoCallUser caller) async {
            // Optionally save missed call history
          },
        ),
        requireConfig: (ZegoCallInvitationData data) {
          var config = (data.invitees.length > 1)
              ? ZegoCallType.videoCall == data.type
                    ? ZegoUIKitPrebuiltCallConfig.groupVideoCall()
                    : ZegoUIKitPrebuiltCallConfig.groupVoiceCall()
              : ZegoCallType.videoCall == data.type
              ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
              : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall();

          // Track call duration
          config.duration.isVisible = true;
          config.duration.onDurationUpdate = (Duration duration) {
            // Save duration to global variable (updated every second)
            _currentCallDuration = duration.inSeconds;
          };

          return config;
        },
        events: ZegoUIKitPrebuiltCallEvents(
          onCallEnd:
              (ZegoCallEndEvent event, VoidCallback defaultAction) async {
                // Save call history with duration when call ends
                if (_currentChatId.isNotEmpty && _currentCallDuration > 0) {
                  try {
                    final chatService = ChatService();
                    await chatService.addCallHistory(
                      chatId: _currentChatId,
                      isVideoCall:
                          event.invitationData?.type == ZegoCallType.videoCall,
                      callStatus: 'answered',
                      duration: _currentCallDuration,
                    );
                  } catch (e) {
                    // Error saving call history
                  }
                }

                // Reset duration
                _currentCallDuration = 0;
                _currentChatId = '';

                // Call default action
                defaultAction();
              },
        ),
      )
      .catchError((error, stackTrace) {
        // Error initializing Zego
      });
  runApp(ProviderScope(child: MyApp(navigatorKey: navigatorKey)));
}

Future<void> requestPermission() async {
  await [
    Permission.camera,
    Permission.microphone,
    Permission.notification,
  ].request();
}

class MyApp extends ConsumerStatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const MyApp({super.key, required this.navigatorKey});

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
        navigatorKey: widget.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (!_hasSeenSplash) {
      return MaterialApp(
        navigatorKey: widget.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
        home: SplashScreen(onFinished: _onSplashFinished),
      );
    }

    // watching authStateProvider -> listens to firebase auth changes
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      navigatorKey: widget.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const AuthenticationWrapper();
          } else {
            return const UserLoginScreen();
          }
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, stackTrace) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text("Error: $error"),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => ref.invalidate(authStateProvider),
                  child: Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
