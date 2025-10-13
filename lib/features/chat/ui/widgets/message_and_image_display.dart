import 'package:chatapp_flutter/features/chat/model/message_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/audio_message_widget.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/image_full_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_status_icon.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:flutter/material.dart';

class MessageAndImageDisplay extends StatelessWidget {
  final bool isMe;
  final UserModel otherUser;
  final MessageModel message;

  const MessageAndImageDisplay({
    super.key,
    required this.isMe,
    required this.otherUser,
    required this.message,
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
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: message.type == 'image' ? 10 : 10,
                vertical: message.type == 'image' ? 10 : 10,
              ),
              decoration: BoxDecoration(
                color: isMe ? Colors.blue : Colors.grey[300],
                borderRadius: isMe
                    ? const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(2),
                      )
                    : const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                        bottomLeft: Radius.circular(2),
                        bottomRight: Radius.circular(24),
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Audio message display
                  if (message.type == 'audio') ...[
                    AudioMessageWidget(
                      audioUrl: message.audioUrl ?? '',
                      audioDuration: message.audioDuration ?? 0,
                      isMe: isMe,
                    ),
                  ]
                  // image display
                  else if (message.type == 'image' &&
                      message.imageUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: GestureDetector(
                        onTap: () =>
                            showFullScreenImage(message.imageUrl!, context),
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: 250,
                            maxHeight: 300,
                          ),
                          child: Image.network(
                            message.imageUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return SizedBox(
                                height: 200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                color: Colors.grey[300],
                                child: Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    // Display caption if exists
                    if (message.message.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        message.message,
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ]
                  // Text message (for regular messages)
                  else if (message.message.isNotEmpty)
                    Text(
                      message.message,
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                      ),
                    ),
                  SizedBox(height: 4),
                  Padding(
                    padding: message.type == 'image'
                        ? EdgeInsets.only(left: 0, bottom: 5)
                        : EdgeInsets.zero,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formateMessageTime(message.timestamp),
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black54,
                            fontSize: 10,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          // message status icon
                          buildMessagesStatusIcon(message, otherUser.uid!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) SizedBox(width: 8),
        ],
      ),
    );
  }
}
