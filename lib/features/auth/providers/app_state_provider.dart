import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_state_provider.g.dart';

/// Manages app lifecycle and user session state
@Riverpod(keepAlive: true)
class AppState extends _$AppState with WidgetsBindingObserver {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  bool build() {
    // Initialize lifecycle observer
    WidgetsBinding.instance.addObserver(this);

    // Cleanup observer when provider is disposed
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });

    _setOnlineStatus(false);

    // Initialize session asynchronously
    initializeUserSession();

    return false; // Initial state: not initialized
  }

  // Handle app lifecycle to update online/offline status
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) async {
    switch (lifecycleState) {
      case AppLifecycleState.resumed:
        _setOnlineStatus(true); // mark online
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        _setOnlineStatus(false); // mark offline
        break;
      default:
        break;
    }
  }

  Future<void> initializeUserSession() async {
    if (state) return; // Already initialized

    final user = _auth.currentUser;
    if (user == null) return;

    try {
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
        await userDoc.update({
          "isOnline": true,
          "lastSeen": FieldValue.serverTimestamp(),
        });
      }

      state = true; // Mark as initialized
    } catch (e) {
      debugPrint('Error initializing user session: $e');
      state = true; // Mark as initialized even on error to prevent blocking
    }
  }

  // Set online status when app is resumed or paused
  Future<void> _setOnlineStatus(bool isOnline) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection("users").doc(user.uid).update({
        "isOnline": isOnline,
        "lastSeen": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error setting online status: $e');
    }
  }

  // Public method to manually set online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    await _setOnlineStatus(isOnline);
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
