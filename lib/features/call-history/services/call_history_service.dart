import 'package:chatapp_flutter/features/call-history/model/call_history_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CallHistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get all call history for current user
  Stream<List<CallHistoryModel>> getCallHistory() {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('messages')
        .where('type', isEqualTo: 'call')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .asyncMap((snapshot) async {
          List<CallHistoryModel> calls = [];

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final chatId = data['chatId'] as String;

            // Check if current user is participant
            final chatDoc = await _firestore
                .collection('chats')
                .doc(chatId)
                .get();
            if (!chatDoc.exists) continue;

            final chatData = chatDoc.data()!;
            final participants = List<String>.from(chatData['participants']);

            if (!participants.contains(currentUserId)) continue;

            // Get other user info
            final otherUserId = participants.firstWhere(
              (id) => id != currentUserId,
              orElse: () => '',
            );

            if (otherUserId.isEmpty) continue;

            final userDoc = await _firestore
                .collection('users')
                .doc(otherUserId)
                .get();
            UserModel? otherUser;
            if (userDoc.exists) {
              otherUser = UserModel.fromMap(userDoc.data()!);
            }

            final call = CallHistoryModel.fromMap(data, currentUserId).copyWith(
              otherUserId: otherUserId,
              otherUserName: otherUser?.name ?? 'Unknown',
              otherUserPhotoUrl: otherUser?.photoURL,
            );

            calls.add(call);
          }

          return calls;
        });
  }

  // Delete call history
  Future<void> deleteCallHistory(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
    } catch (e) {
      throw Exception('Failed to delete call history: $e');
    }
  }

  // Delete multiple call histories
  Future<void> deleteMultipleCallHistories(List<String> messageIds) async {
    try {
      final batch = _firestore.batch();
      for (var id in messageIds) {
        batch.delete(_firestore.collection('messages').doc(id));
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete call histories: $e');
    }
  }

  // Get users for making new call
  Stream<List<UserModel>> getUsersForCall() {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .where('uid', isNotEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data()))
              .where((user) => user.uid != currentUserId)
              .toList();
        });
  }
}

