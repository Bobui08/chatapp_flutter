import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/auth/ui/login_screen.dart';
import 'package:chatapp_flutter/features/auth/ui/state/auth_wrapper.dart';
import 'package:chatapp_flutter/firebase_options.dart';
import 'package:chatapp_flutter/common/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseService.initialize();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    // watching authStateProvider -> listens to firebase auth changes
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
