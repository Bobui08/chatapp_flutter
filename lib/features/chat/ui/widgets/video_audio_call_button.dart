import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

ZegoSendCallInvitationButton actionButton(
  bool isVideo,
  String receiverId,
  String receiverName,
  WidgetRef ref,
  String chatId,
) => ZegoSendCallInvitationButton(
  iconSize: Size(30, 30),
  buttonSize: Size(30, 30),
  resourceID: 'zego_call',
  invitees: [ZegoUIKitUser(id: receiverId, name: receiverName)],
  isVideoCall: isVideo,
  // clickableBackgroundColor: Colors.transparent,
  // unclickableBackgroundColor: Colors.transparent,
  icon: ButtonIcon(
    icon: Icon(
      isVideo ? Ionicons.videocam_outline : Ionicons.call_outline,
      color: Colors.green,
      size: isVideo ? 25 : 22,
    ),
  ),
  onPressed: (code, message, errorInvitees) {
    final chatService = ref.read(chatServiceProvider);
    chatService.addCallHistory(
      chatId: chatId,
      isVideoCall: isVideo,
      callStatus: '_',
    );
  },
);
