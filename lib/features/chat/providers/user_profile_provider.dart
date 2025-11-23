import 'dart:async';
import 'dart:io';

import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/core/services/supabase_service.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/models/user_profile_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_profile_provider.g.dart';

@riverpod
class UserProfile extends _$UserProfile {
  @override
  ProfileState build() {
    final sharedPrefs = ref.watch(localStorageServiceProvider);

    final cachedProfile = sharedPrefs.getCachedUserProfile();
    if (cachedProfile != null) {
      state = cachedProfile.copyWith(isLoading: true);
    } else {
      state = ProfileState(isLoading: true);
    }

    ref.listen(authStateProvider, (previous, next) {
      next.whenData((user) {
        if (user != null) {
          if (state.userId != user.uid) {
            loadUserData(user);
          }
        } else {
          state = ProfileState(isLoading: false);
        }
      });
    });

    final authState = ref.read(authStateProvider);
    authState.whenData((user) {
      if (user != null) {
        loadUserData(user);
      }
    });

    return state;
  }

  // load user data from firebase
  Future<void> loadUserData([User? user]) async {
    final currentUser = user ?? FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      state = ProfileState(isLoading: false);
      return;
    }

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

        final newState = ProfileState(
          userId: currentUser.uid,
          name: data["name"],
          email: data["email"],
          photoURL: data["photoURL"],
          createdAt: createdAt,
          isLoading: false,
        );

        state = newState;

        ref.read(localStorageServiceProvider).cacheUserProfile(newState);
      } else {
        state = ProfileState(userId: currentUser.uid, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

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

      String? publicUrl = await SupabaseService.uploadFileWithSDK(
        bucket: 'avatars',
        path: fileName,
        file: file,
      );

      if (publicUrl == null) {
        print("SDK upload failed, trying HTTP method...");
        publicUrl = await SupabaseService.uploadFile(
          bucket: 'avatars',
          path: fileName,
          file: file,
        );
      }

      if (publicUrl == null) {
        throw Exception(
          'Failed to upload image to Supabase. Please check bucket permissions.',
        );
      }

      print("File uploaded successfully. URL: $publicUrl");

      await FirebaseFirestore.instance.collection("users").doc(user.uid).update(
        {"photoURL": publicUrl},
      );
      print("Firestore updated successfully");

      state = state.copyWith(photoURL: publicUrl, isUpLoading: false);
      return true;
    } catch (e) {
      print("Error uploading profile picture: $e");
      state = state.copyWith(isUpLoading: false, error: e.toString());
      return false;
    }
  }
}
