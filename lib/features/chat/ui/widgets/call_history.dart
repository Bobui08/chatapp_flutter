import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:flutter/material.dart';

class CallHistory extends StatelessWidget {
  final bool isMe;
  final ChatScreen widget;
  final MessageModel message;
  final bool isMissed;
  final bool isVideo;

  const CallHistory({
    super.key,
    required this.isMe,
    required this.widget,
    required this.message,
    required this.isMissed,
    required this.isVideo,
  });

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
              backgroundImage: widget.otherUser.photoURL != null
                  ? NetworkImage(widget.otherUser.photoURL!)
                  : null,
              child: widget.otherUser.photoURL == null
                  ? Text(
                      widget.otherUser.name != null &&
                              widget.otherUser.name!.isNotEmpty
                          ? widget.otherUser.name![0].toLowerCase()
                          : 'U',
                    )
                  : null,
            ),
            SizedBox(width: 8),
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
                Icon(
                  isVideo ? Icons.videocam : Icons.call,
                  color: Colors.green,
                ),
                SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMissed
                          ? (isMe ? 'Call not answered' : 'Miss call')
                          : "${isVideo ? 'Video' : 'Audio'} call",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      formateMessageTime(message.timestamp),
                      style: TextStyle(
                        color: Colors.green.withValues(alpha: 0.7),
                        fontSize: 10,
                      ),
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
