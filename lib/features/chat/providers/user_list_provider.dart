import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/models/user_list_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_list_provider.g.dart';

@riverpod
class UserList extends _$UserList {
  @override
  UserListTileState build(UserModel user) {
    // Initialize and check relationship
    _checkRelationship();
    return UserListTileState();
  }

  /// Check the friendship/request status between current user and this user
  Future<void> _checkRelationship() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final chatService = ref.read(chatServiceProvider);
    final currentUserId = currentUser.uid;
    final friends = await chatService.areUsersFriends(currentUserId, user.uid!);

    if (friends) {
      state = state.copyWith(
        areFriends: true,
        requestStatus: null,
        isRequestSender: false,
        pendingRequestId: null,
      );
      return;
    }

    final sentRequestId = '${currentUserId}_${user.uid}';
    final receiverRequestId = '${user.uid}_$currentUserId';

    final sendRequestDoc = await FirebaseFirestore.instance
        .collection('messageRequests')
        .doc(sentRequestId)
        .get();

    final receiverRequestDoc = await FirebaseFirestore.instance
        .collection('messageRequests')
        .doc(receiverRequestId)
        .get();

    String? finalStatus;
    bool isSender = false;
    String? requestId;

    if (sendRequestDoc.exists) {
      final sentStatus = sendRequestDoc['status'];
      if (sentStatus == 'pending') {
        finalStatus = 'pending';
        isSender = true;
        requestId = sentRequestId;
      }
    }

    if (receiverRequestDoc.exists && finalStatus == null) {
      final receiverStatus = receiverRequestDoc['status'];
      if (receiverStatus == 'pending') {
        finalStatus = 'pending';
        isSender = false;
        requestId = receiverRequestId;
      }
    }

    state = state.copyWith(
      areFriends: false,
      requestStatus: finalStatus,
      isRequestSender: isSender,
      pendingRequestId: requestId,
    );
  }

  /// Send a friend request to this user
  Future<String> sendRequest() async {
    state = state.copyWith(isLoading: true);
    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.sendMessageRequest(
      user.uid!,
      user.name!,
      user.email!,
    );

    if (result == 'success') {
      state = state.copyWith(
        isLoading: false,
        requestStatus: 'pending',
        isRequestSender: true,
        pendingRequestId:
            '${FirebaseAuth.instance.currentUser!.uid}_${user.uid}',
      );
    } else {
      state = state.copyWith(isLoading: false);
    }
    return result;
  }

  /// Accept a friend request from this user
  Future<String> acceptRequest() async {
    if (state.pendingRequestId == null) return 'No request id';
    state = state.copyWith(isLoading: true);
    final chatService = ref.read(chatServiceProvider);
    final result = await chatService.acceptMessageRequest(
      state.pendingRequestId!,
      user.uid!,
    );
    if (result == 'success') {
      state = state.copyWith(
        isLoading: false,
        requestStatus: null,
        areFriends: true,
        isRequestSender: false,
        pendingRequestId: null,
      );
      // Refresh providers
      ref.invalidate(requestsProvider);
      ref.invalidate(chatsProvider);
    } else {
      state = state.copyWith(isLoading: false);
    }
    return result;
  }
}
