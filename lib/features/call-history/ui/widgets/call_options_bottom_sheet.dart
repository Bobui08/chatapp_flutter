import 'package:chatapp_flutter/features/call-history/model/call_history_model.dart';
import 'package:chatapp_flutter/features/call-history/providers/call_history_provider.dart';
import 'package:chatapp_flutter/features/profile/ui/other_user_profile_screen.dart';
import 'package:chatapp_flutter/utils/chat_id.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:chatapp_flutter/main.dart';

class CallOptionsBottomSheet extends ConsumerWidget {
  final CallHistoryModel call;

  const CallOptionsBottomSheet({super.key, required this.call});

  void _makeCall(BuildContext context, bool isVideo) {
    if (call.otherUserId == null) return;

    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    // Generate proper chatId with both user IDs
    final chatId = generateChatID(currentUserId, call.otherUserId!);

    // Set current chat ID for call history tracking
    setCurrentChatId(chatId, isVideo: isVideo);

    ZegoUIKitPrebuiltCallInvitationService().send(
      invitees: [
        ZegoCallUser(call.otherUserId!, call.otherUserName ?? 'Unknown'),
      ],
      isVideoCall: isVideo,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 16),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: call.otherUserPhotoUrl != null
                      ? NetworkImage(call.otherUserPhotoUrl!)
                      : null,
                  child: call.otherUserPhotoUrl == null
                      ? Text(
                          call.otherUserName?.substring(0, 1).toUpperCase() ??
                              'U',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    call.otherUserName ?? 'Unknown',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Divider(height: 1),

          // Options
          _buildOption(
            context,
            icon: Icons.videocam,
            title: 'Video Call',
            color: Colors.green,
            onTap: () => _makeCall(context, true),
          ),
          _buildOption(
            context,
            icon: Icons.phone,
            title: 'Audio Call',
            color: Colors.blue,
            onTap: () => _makeCall(context, false),
          ),
          _buildOption(
            context,
            icon: Icons.person,
            title: 'View Profile',
            color: Colors.grey[700]!,
            onTap: () {
              if (call.otherUserId != null) {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OtherUserProfileScreen(userId: call.otherUserId!),
                  ),
                );
              }
            },
          ),
          _buildOption(
            context,
            icon: Icons.delete_outline,
            title: 'Delete from History',
            color: Colors.red,
            onTap: () async {
              Navigator.pop(context);
              await ref
                  .read(callHistoryServiceProvider)
                  .deleteCallHistory(call.messageId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Deleted from call history')),
                );
              }
            },
          ),

          SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}
