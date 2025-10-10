import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:flutter/material.dart';

class CallHistory extends StatelessWidget {
  final bool isMe;
  final UserModel otherUser;
  final MessageModel message;
  final bool isMissed;
  final bool isVideo;

  const CallHistory({
    super.key,
    required this.isMe,
    required this.otherUser,
    required this.message,
    required this.isMissed,
    required this.isVideo,
  });

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds == 0) return '';

    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              backgroundImage: otherUser.photoURL != null
                  ? NetworkImage(otherUser.photoURL!)
                  : null,
              child: otherUser.photoURL == null
                  ? Text(
                      otherUser.name != null && otherUser.name!.isNotEmpty
                          ? otherUser.name![0].toLowerCase()
                          : 'U',
                    )
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(10),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.green, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Call icon with gradient background
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isMissed
                          ? [Colors.red.shade300, Colors.red.shade400]
                          : [Colors.green.shade300, Colors.green.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isMissed ? Colors.red : Colors.green)
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isVideo ? Icons.videocam : Icons.call,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Call type text
                    Text(
                      isMissed
                          ? (isVideo
                                ? 'Missed video call'
                                : 'Missed voice call')
                          : "${isVideo ? 'Video' : 'Audio'} call",
                      style: TextStyle(
                        color: isMissed
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    // Duration and time row
                    Row(
                      children: [
                        // Duration chip (only show if call was answered)
                        if (!isMissed &&
                            message.callDuration != null &&
                            message.callDuration! > 0) ...[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 11,
                                  color: Colors.green.shade600,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  _formatDuration(message.callDuration),
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6),
                        ],
                        // Time
                        Text(
                          formateMessageTime(message.timestamp),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
