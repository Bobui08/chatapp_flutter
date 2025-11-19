import 'dart:async';
import 'dart:io';

import 'package:chatapp_flutter/features/chat/model/user_profile_model.dart';
import 'package:chatapp_flutter/common/services/supabase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ProfileNotifier extends StateNotifier<ProfileState> {
  late final StreamSubscription<User?> _authSubscription;

  ProfileNotifier() : super(ProfileState(isLoading: true)) {
    _listenToAuthChanges();
  }

  // listen to firebase auth state changes
  void _listenToAuthChanges() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        if (state.userId != user.uid) {
          // only reload data if user is different
          loadUserData(user);
        }
      } else {
        state = ProfileState(isLoading: false);
      }
    });
  }

  // load user data from firebase
  Future<void> loadUserData([User? user]) async {
    final currentUser = user ?? FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      state = ProfileState(isLoading: false);
      return Future.value();
    }

    state = state.copyWith(isLoading: true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        DateTime? createdAt;
        if (data["createdAt"] != null) {
          if (data["createdAt"] is Timestamp) {
            createdAt = (data["createdAt"] as Timestamp).toDate();
          } else if (data["createdAt"] is DateTime) {
            createdAt = data["createdAt"] as DateTime;
          }
        }

        state = ProfileState(
          userId: currentUser.uid,
          name: data["name"],
          email: data["email"],
          photoURL: data["photoURL"],
          createdAt: createdAt,
          isLoading: false,
        );
      } else {
        state = ProfileState(userId: currentUser.uid, isLoading: false);
      }
    } catch (e) {
      state = ProfileState(userId: currentUser.uid, isLoading: false);
    }
    return Future.value();
  }

  // force refresh user data
  void refreshUserData() {
    loadUserData();
  }

  // pick and upload image from gallery
  Future<bool> updateprofilePicture() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return false;
    state = state.copyWith(isUpLoading: true);

    File file = File(pickedFile.path);

    try {
      // upload to supabase storage
      final fileName =
          "${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg";
      final filePath = "avatars/$fileName";

      print("Uploading file to Supabase: $filePath");

      // Try SDK method first (recommended)
      String? publicUrl = await SupabaseService.uploadFileWithSDK(
        bucket: 'avatars',
        path: fileName,
        file: file,
      );

      // Fallback to HTTP method if SDK fails
      if (publicUrl == null) {
        print("SDK upload failed, trying HTTP method...");
        publicUrl = await SupabaseService.uploadFile(
          bucket: 'avatars',
          path: fileName,
          file: file,
        );
      }

      if (publicUrl == null) {
        throw Exception('Failed to upload image to Supabase. Please check bucket permissions.');
      }

      print("File uploaded successfully. URL: $publicUrl");

      // update user profile in firestore
      await FirebaseFirestore.instance.collection("users").doc(user.uid).update(
        {"photoURL": publicUrl},
      );
      print("Firestore updated successfully");

      // update user profile in state
      state = state.copyWith(photoURL: publicUrl, isUpLoading: false);
      return true;
    } catch (e) {
      print("Error uploading profile picture: $e");
      state = state.copyWith(
        isUpLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}

// provider
final userProfileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
      return ProfileNotifier();
    });
