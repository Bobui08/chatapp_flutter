import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:chatapp_flutter/core/services/presence_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_state_provider.g.dart';

@Riverpod(keepAlive: true)
class AppState extends _$AppState with WidgetsBindingObserver {
  // Lazy getters to prevent accessing Firebase before it's initialized
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);

    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });

    Future.microtask(() => initializeUserSession());

    return false;
  }

  // Handle app lifecycle to update online/offline status
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) async {
    final presenceService = ref.read(presenceServiceProvider);

    switch (lifecycleState) {
      case AppLifecycleState.resumed:
        presenceService.configureUserPresence();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        presenceService.setOffline();
        break;
      default:
        break;
    }
  }

  Future<void> initializeUserSession() async {
    if (state) return;

    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final presenceService = ref.read(presenceServiceProvider);
      await presenceService.configureUserPresence();

      final userDoc = _firestore.collection("users").doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          "uid": user.uid,
          "name": user.displayName ?? '',
          "email": user.email ?? '',
          "photoURL": user.photoURL ?? '',
          "provider": _getProvider(user),
          "isOnline": true,
          "lastSeen": FieldValue.serverTimestamp(),
          "createdAt": FieldValue.serverTimestamp(),
        });
      } else {
        await userDoc.update({"lastSeen": FieldValue.serverTimestamp()});
      }

      state = true;
    } catch (e) {
      debugPrint('Error initializing user session: $e');
      state = true;
    }
  }

  // Detects which provider user used (email or google)
  String _getProvider(User user) {
    for (final info in user.providerData) {
      if (info.providerId == "google.com") {
        return "google";
      }
      if (info.providerId == "password") {
        return "email";
      }
    }
    return "email";
  }
}
