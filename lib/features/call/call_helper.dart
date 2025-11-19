import 'package:flutter/material.dart';
import '../../common/services/videosdk_service.dart';
import '../../features/chat/services/chat_service.dart';
import 'call_screen.dart';

class CallHelper {
  // Start a new call
  static Future<void> startCall({
    required BuildContext context,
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
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Create or validate meeting
      final String finalMeetingId;
      if (meetingId != null && meetingId.isNotEmpty) {
        final isValid = await VideoSDKService.validateMeeting(meetingId);
        if (!isValid) {
          if (context.mounted) {
            Navigator.pop(context); // Close loading
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Invalid meeting ID')),
            );
          }
          return;
        }
        finalMeetingId = meetingId;
      } else {
        finalMeetingId = await VideoSDKService.createMeeting();
      }

      if (context.mounted) {
        Navigator.pop(context); // Close loading
        
        // Navigate to call screen and wait for result
        final callDuration = await Navigator.push<int>(
          context,
          MaterialPageRoute(
            builder: (context) => CallScreen(
              meetingId: finalMeetingId,
              userName: userName,
              isVideoCall: isVideoCall,
            ),
          ),
        );

        // Save call history to Firestore if chatId is provided
        if (chatId != null && chatId.isNotEmpty) {
          final chatService = ChatService();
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
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting call: $e')),
        );
      }
    }
  }

  // Join an existing call
  static Future<void> joinCall({
    required BuildContext context,
    required String meetingId,
    required String userName,
    required bool isVideoCall,
  }) async {
    await startCall(
      context: context,
      userName: userName,
      isVideoCall: isVideoCall,
      meetingId: meetingId,
    );
  }
}
