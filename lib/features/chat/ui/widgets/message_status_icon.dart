import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Widget buildMessagesStatusIcon(MessageModel message, uid) {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  //  only show status for messages sent by current user
  if (message.senderId != currentUserId) return const SizedBox.shrink();

  return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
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
      final isMessageRead = message.readBy?.containsKey(uid) ?? false;

      if (isMessageRead) {
        return const Icon(Icons.done_all, color: Colors.white, size: 16);
      } else if (isReceiverOnline) {
        // receiver is online but not read the message
        return const Icon(Icons.done_all, color: Colors.black54, size: 16);
      } else {
        //  receiver is offline
        return const Icon(Icons.check, color: Colors.black54, size: 16);
      }
    },
  );
}
