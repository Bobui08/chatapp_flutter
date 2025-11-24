import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/call_history.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_and_image_display.dart';
import 'package:chatapp_flutter/utils/data_time_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatMessageList extends ConsumerStatefulWidget {
  final String chatId;
  final UserModel otherUser;
  final ScrollController scrollController;
  final ValueNotifier<List<MessageModel>> pendingMessages;

  const ChatMessageList({
    super.key,
    required this.chatId,
    required this.otherUser,
    required this.scrollController,
    required this.pendingMessages,
  });

  @override
  ConsumerState<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends ConsumerState<ChatMessageList> {
  Timer? _readStatusTimer;
  List<String> unreadMessagesIds = [];

  @override
  void dispose() {
    _readStatusTimer?.cancel();
    super.dispose();
  }

  // message read handler
  Future<void> _markAsRead() async {
    _readStatusTimer?.cancel();
    _readStatusTimer = Timer(const Duration(milliseconds: 500), () async {
      final chatService = ref.read(chatServiceProvider);
      await chatService.markMessagesAsRead(widget.chatId);
      unreadMessagesIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatsProvider);
    final chatService = ref.read(chatServiceProvider);

    // Try to find chat in provider
    ChatModel? currentChat;
    if (chatsAsync.hasValue) {
      try {
        currentChat = chatsAsync.value!.firstWhere(
          (chat) => chat.chatId == widget.chatId,
        );
      } catch (_) {
        currentChat = null;
      }
    }

    if (currentChat != null) {
      return _buildMessageList(currentChat);
    }

    // If not in list, fetch it
    return FutureBuilder<ChatModel?>(
      future: chatService.getChat(widget.chatId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final fetchedChat = snapshot.data;
        return _buildMessageList(fetchedChat);
      },
    );
  }

  Widget _buildMessageList(ChatModel? chatModel) {
    final chatService = ref.read(chatServiceProvider);
    final currentUser = FirebaseAuth.instance.currentUser;
    DateTime? startAfter;

    if (chatModel != null && currentUser != null) {
      final deletedAtMap = chatModel.deletedAt;
      if (deletedAtMap.containsKey(currentUser.uid)) {
        final timestamp = deletedAtMap[currentUser.uid];
        if (timestamp is Timestamp) {
          startAfter = timestamp.toDate();
        } else if (timestamp is String) {
          startAfter = DateTime.tryParse(timestamp);
        }
      }
    }

    return StreamBuilder<List<MessageModel>>(
      stream: chatService.getChatMessages(
        widget.chatId,
        startAfter: startAfter,
      ),
      builder: (context, snapshot) {
        // loading - only show if no data yet
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // error
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final firestoreMessages = snapshot.data!;

        return ValueListenableBuilder<List<MessageModel>>(
          valueListenable: widget.pendingMessages,
          builder: (context, pendingMessagesList, child) {
            final allMessagesMap = <String, MessageModel>{};

            for (final msg in firestoreMessages) {
              allMessagesMap[msg.messageId] = msg;
            }

            for (final msg in pendingMessagesList) {
              if (!allMessagesMap.containsKey(msg.messageId)) {
                allMessagesMap[msg.messageId] = msg;
              }
            }

            final allMessages = allMessagesMap.values.toList()
              ..sort((a, b) {
                if (a.timestamp == null) return 1;
                if (b.timestamp == null) return -1;
                return b.timestamp!.compareTo(a.timestamp!);
              });

            if (snapshot.hasData && firestoreMessages.isNotEmpty) {
              final currentUserId = FirebaseAuth.instance.currentUser!.uid;
              final hasUnreadMessages = firestoreMessages.any(
                (msg) =>
                    msg.senderId != currentUserId &&
                    !(msg.readBy?.containsKey(currentUserId) ?? false),
              );
              if (hasUnreadMessages) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _markAsRead();
                });
              }
            }
            // empty chat ui
            if (allMessages.isEmpty) {
              return const Center(
                child: Text(
                  "No messages yet. Start conversation!",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }
            //  build message list
            return ListView.builder(
              reverse: true,
              controller: widget.scrollController,
              itemCount: allMessages.length,
              itemBuilder: (context, index) {
                final message = allMessages[index];
                // Use messageId as key to prevent widget reuse issues
                final key = ValueKey(message.messageId);
                final isMe =
                    message.senderId == FirebaseAuth.instance.currentUser!.uid;
                final isSystem = message.type == 'system';
                final isCall = message.type == 'call';
                final isMissed =
                    message.callStatus == 'missed' ||
                    message.callStatus == 'cancelled';
                final isVideo = message.callType == 'video';
                final showDateHeader = shouldShowDateHeader(allMessages, index);

                return Column(
                  key: key,
                  children: [
                    // show the date header on message
                    if (showDateHeader)
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            const Expanded(child: Divider()),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                formatDateHeader(message.timestamp),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                      ),
                    // message content
                    if (isSystem)
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          message.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    // display audio and video call history
                    else if (isCall)
                      CallHistory(
                        isMe: isMe,
                        otherUser: widget.otherUser,
                        message: message,
                        isMissed: isMissed,
                        isVideo: isVideo,
                      )
                    // display the text message and image
                    else
                      MessageAndImageDisplay(
                        isMe: isMe,
                        otherUser: widget.otherUser,
                        message: message,
                        chatId: widget.chatId,
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
