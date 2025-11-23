import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:chatapp_flutter/features/call/call_helper.dart';

Widget actionButton(
  BuildContext context,
  WidgetRef ref,
  bool isVideo,
  String receiverId,
  String receiverName,
  String chatId,
) {
  final currentUser = FirebaseAuth.instance.currentUser;
  final userName = currentUser?.displayName ?? 'User';

  return IconButton(
    icon: Icon(
      isVideo ? Ionicons.videocam_outline : Ionicons.call_outline,
      color: Colors.green,
      size: isVideo ? 25 : 22,
    ),
    onPressed: () async {
      // Start the call
      await CallHelper.startCall(
        context: context,
        ref: ref,
        userName: userName,
        isVideoCall: isVideo,
        chatId: chatId,
      );
    },
  );
}
