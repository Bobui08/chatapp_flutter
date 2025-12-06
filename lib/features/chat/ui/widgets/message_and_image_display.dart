import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/audio_message_widget.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/image_full_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_status_icon.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MessageAndImageDisplay extends StatelessWidget {
  final bool isMe;
  final UserModel? otherUser;
  final MessageModel message;
  final String chatId;
  final ChatModel? chat;

  const MessageAndImageDisplay({
    super.key,
    required this.isMe,
    this.otherUser,
    required this.message,
    required this.chatId,
    this.chat,
  });

  @override
  Widget build(BuildContext context) {
    final isGroup = chat?.isGroup ?? false;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            if (isGroup)
              FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(message.senderId)
                    .get(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, size: 16, color: Colors.white),
                    );
                  }
                  final userData =
                      snapshot.data!.data() as Map<String, dynamic>?;
                  final photoUrl = userData?['photoURL'] as String?;
                  final name = userData?['name'] as String? ?? 'User';

                  return CircleAvatar(
                    radius: 16,
                    backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                        ? CachedNetworkImageProvider(photoUrl)
                        : null,
                    child: photoUrl == null || photoUrl.isEmpty
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'U',
                            style: const TextStyle(fontSize: 12),
                          )
                        : null,
                  );
                },
              )
            else if (otherUser != null)
              CircleAvatar(
                radius: 16,
                backgroundImage:
                    otherUser!.photoURL != null &&
                        otherUser!.photoURL!.isNotEmpty
                    ? CachedNetworkImageProvider(otherUser!.photoURL!)
                    : null,
                child:
                    otherUser!.photoURL == null || otherUser!.photoURL!.isEmpty
                    ? Text(
                        otherUser!.name != null && otherUser!.name!.isNotEmpty
                            ? otherUser!.name![0].toUpperCase()
                            : 'U',
                        style: const TextStyle(fontSize: 12),
                      )
                    : null,
              ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isMe && isGroup)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('users')
                          .doc(message.senderId)
                          .get(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        final userData =
                            snapshot.data!.data() as Map<String, dynamic>?;
                        final name = userData?['name'] as String? ?? 'User';
                        return Text(
                          name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ),
                Container(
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
                      else if (message.type == 'image') ...[
                        if (message.imageUrls != null &&
                            message.imageUrls!.isNotEmpty) ...[
                          _buildImageGrid(context, message.imageUrls!),
                        ] else if (message.imageUrl != null) ...[
                          _buildSingleImage(context, message.imageUrl!),
                        ],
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
                              buildMessagesStatusIcon(
                                message,
                                otherUserId: otherUser?.uid,
                                chat: chat,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildSingleImage(BuildContext context, String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: GestureDetector(
        onTap: () => showFullScreenImage(
          context,
          imageUrls: [imageUrl],
          initialIndex: 0,
          chatId: chatId,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 250, maxHeight: 300),
          child: _buildNetworkImage(imageUrl),
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context, List<String> imageUrls) {
    if (imageUrls.length == 1) {
      return _buildSingleImage(context, imageUrls.first);
    }

    int crossAxisCount = 2;
    int itemCount = imageUrls.length;
    if (itemCount >= 4) {
      itemCount = 4;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 250),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          final imageUrl = imageUrls[index];
          final isLastItem = index == 3 && imageUrls.length > 4;
          final remainingCount = imageUrls.length - 4;

          return GestureDetector(
            onTap: () {
              showFullScreenImage(
                context,
                imageUrls: imageUrls,
                initialIndex: index,
                chatId: chatId,
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildNetworkImage(imageUrl),
                  if (isLastItem)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(
                        child: Text(
                          '+$remainingCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNetworkImage(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          color: Colors.grey[300],
          width: double.infinity,
          height: double.infinity,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.broken_image, size: 30, color: Colors.grey),
      ),
      fadeInDuration: const Duration(milliseconds: 100),
      memCacheWidth: 400,
    );
  }
}
