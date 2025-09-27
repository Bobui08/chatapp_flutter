import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppStateManager extends ChangeNotifier with WidgetsBindingObserver {
  // Quản lý state bằng cách gọi notifyListeners() khi có thay đổi.
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isInitialized = false;

  AppStateManager() {
    // listen to app lifecycle changes (resume, pause, inactive, detached)
    WidgetsBinding.instance.addObserver(this);
    _setOnlineStatus(false);
    // Initialize session when class is created
    initializeUserSession();
  }

  // handle app lifecycle to update online/offline status
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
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
    if (_isInitialized) return;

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
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing user session: $e');
      _isInitialized = true;
    }
  }

  // set online status when app is resumed or paused
  Future<void> _setOnlineStatus(bool isOnline) async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await _firestore.collection("users").doc(user.uid).update({
        "isOnline": isOnline,
        "lastSeen": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error setting online status: $e');
    }
  }

  //  public method to manually set online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    await _setOnlineStatus(isOnline);
  }

  // detects which provider user used (email or google)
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

  bool get isInitialized => _isInitialized;
}

// Provider
final appStateManagerProvider = ChangeNotifierProvider<AppStateManager>((ref) {
  return AppStateManager();
});
