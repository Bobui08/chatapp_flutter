import 'dart:async';
import 'package:chatapp_flutter/features/auth/providers/app_state_provider.dart';
import 'package:chatapp_flutter/features/home/app_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthenticationWrapper extends ConsumerStatefulWidget {
  const AuthenticationWrapper({super.key});

  @override
  ConsumerState<AuthenticationWrapper> createState() =>
      _AuthenticationWrapperState();
}

class _AuthenticationWrapperState extends ConsumerState<AuthenticationWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializedSession();
  }

  Future<void> _initializedSession() async {
    try {
      final appStateNotifier = ref.read(appStateProvider.notifier);

      // Timeout 10s
      await Future.any([
        appStateNotifier.initializeUserSession(),
        Future.delayed(
          const Duration(seconds: 10),
          () => throw TimeoutException("Session initialization timed out"),
        ),
      ]);

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing session: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text("Setting up your account..."),
            ],
          ),
        ),
      );
    }
    // Once initialized, show the main screen
    return const AppMainScreen();
  }
}
