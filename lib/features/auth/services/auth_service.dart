import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp_flutter/core/services/presence_service.dart';
import 'package:chatapp_flutter/utils/operation_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_service.g.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Ref _ref;

  AuthService(this._ref);

  Future<Result<void, String>> signUpUser({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        return const Failure("Please enter all fields");
      }
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Update user profile
      await cred.user!.updateDisplayName(name);
      await _firestore.collection("users").doc(cred.user!.uid).set({
        "uid": cred.user!.uid,
        "name": name,
        "email": email,
        "photoURL": null,
        "isOnline": false,
        "provider": "email",
        'lastSeen': FieldValue.serverTimestamp(),
        "createdAt": FieldValue.serverTimestamp(),
      });

      // Initialize presence
      final presenceService = _ref.read(presenceServiceProvider);
      await presenceService.configureUserPresence();

      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // Login with online status update
  Future<Result<void, String>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return const Failure("Please enter all fields");
      }
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      // Update online status after login
      if (_auth.currentUser != null) {
        // Update Firestore (legacy/backup)
        await _firestore.collection('users').doc(_auth.currentUser!.uid).update(
          {'isOnline': true, 'lastSeen': FieldValue.serverTimestamp()},
        );

        // Initialize presence (RTDB)
        final presenceService = _ref.read(presenceServiceProvider);
        await presenceService.configureUserPresence();
      }
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  //Logout with online status update
  Future<void> signOut() async {
    if (_auth.currentUser != null) {
      // Set offline in RTDB
      final presenceService = _ref.read(presenceServiceProvider);
      await presenceService.setOffline();

      // Set offline in Firestore
      await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
    await _auth.signOut();
  }
}

@riverpod
AuthService authService(AuthServiceRef ref) {
  return AuthService(ref);
}
