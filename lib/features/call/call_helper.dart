import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/videosdk_service.dart';

class CallHelper {
  // Start a new call
  static Future<void> startCall({
    required BuildContext context,
    required WidgetRef ref,
    required String userName,
    required bool isVideoCall,
    String? meetingId,
    String? chatId,
  }) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Create or validate meeting
      final String finalMeetingId;
      if (meetingId != null && meetingId.isNotEmpty) {
        final isValid = await VideoSDKService.validateMeeting(meetingId);
        if (!isValid) {
          if (context.mounted) {
            Navigator.pop(context); // Close loading
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Invalid meeting ID')));
          }
          return;
        }
        finalMeetingId = meetingId;
      } else {
        finalMeetingId = await VideoSDKService.createMeeting();
      }

      if (context.mounted) {
        context.pop(); // Close loading

        // Navigate to call screen and wait for result
        final callDuration = await context.push<int>(
          Routes.call,
          extra: {
            'meetingId': finalMeetingId,
            'userName': userName,
            'isVideoCall': isVideoCall,
          },
        );

        // Save call history to Firestore if chatId is provided
        if (chatId != null && chatId.isNotEmpty) {
          final chatService = ref.read(chatServiceProvider);
          await chatService.addCallHistory(
            chatId: chatId,
            isVideoCall: isVideoCall,
            callStatus: callDuration != null && callDuration > 0
                ? 'answered'
                : 'cancelled',
            duration: callDuration ?? 0,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        context.pop(); // Close loading
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error starting call: $e')));
      }
    }
  }

  // Join an existing call
  static Future<void> joinCall({
    required BuildContext context,
    required WidgetRef ref,
    required String meetingId,
    required String userName,
    required bool isVideoCall,
  }) async {
    await startCall(
      context: context,
      ref: ref,
      userName: userName,
      isVideoCall: isVideoCall,
      meetingId: meetingId,
    );
  }
}
