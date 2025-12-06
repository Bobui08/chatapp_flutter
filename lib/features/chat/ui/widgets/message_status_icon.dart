import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Widget buildMessagesStatusIcon(
  MessageModel message, {
  String? otherUserId,
  ChatModel? chat,
}) {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  if (message.senderId != currentUserId) return const SizedBox.shrink();

  // Group Chat Logic
  if (chat != null && chat.isGroup) {
    final participants = chat.participants
        .where((id) => id != currentUserId)
        .toList();
    if (participants.isEmpty)
      return const Icon(Icons.check, color: Colors.black54, size: 16);

    final allRead = participants.every(
      (id) => message.readBy?.containsKey(id) ?? false,
    );

    if (allRead) {
      return const Icon(Icons.done_all, color: Colors.blue, size: 16);
    } else {
      final anyRead = participants.any(
        (id) => message.readBy?.containsKey(id) ?? false,
      );
      if (anyRead) {
        return const Icon(Icons.done_all, color: Colors.black54, size: 16);
      } else {
        return const Icon(Icons.check, color: Colors.black54, size: 16);
      }
    }
  }

  // 1-on-1 Chat Logic
  if (otherUserId == null) return const SizedBox.shrink();

  return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('users')
        .doc(otherUserId)
        .snapshots(),
    builder: (context, userSnapshot) {
      bool isReceiverOnline = false;
      //  check if user document exists and isOnline is true
      if (userSnapshot.hasData && userSnapshot.data!.exists) {
        final userData = userSnapshot.data!.data();
        if (userData != null) {
          isReceiverOnline = userData['isOnline'] ?? false;
        }
      }
      // check if the receiver has read this message
      final isMessageRead = message.readBy?.containsKey(otherUserId) ?? false;

      if (isMessageRead) {
        return const Icon(Icons.done_all, color: Colors.blue, size: 16);
      } else if (isReceiverOnline) {
        return const Icon(Icons.done_all, color: Colors.black54, size: 16);
      } else {
        return const Icon(Icons.check, color: Colors.black54, size: 16);
      }
    },
  );
}
