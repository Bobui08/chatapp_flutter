import 'dart:async';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/call_history.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_and_image_display.dart';
import 'package:chatapp_flutter/utils/data_time_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:chatapp_flutter/features/chat/providers/chat_messages_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/message_skeleton.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chatapp_flutter/models/chat_model.dart';

class ChatMessageList extends ConsumerStatefulWidget {
  final String chatId;
  final UserModel? otherUser;
  final ChatModel? chat;
  final ScrollController scrollController;
  final ValueNotifier<List<MessageModel>> pendingMessages;

  const ChatMessageList({
    super.key,
    required this.chatId,
    this.otherUser,
    this.chat,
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
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _readStatusTimer?.cancel();
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (widget.scrollController.position.pixels >=
        widget.scrollController.position.maxScrollExtent - 200) {
      ref.read(chatMessagesNotifierProvider(widget.chatId).notifier).loadMore();
    }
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
    final messagesAsync = ref.watch(
      chatMessagesNotifierProvider(widget.chatId),
    );
    final notifier = ref.read(
      chatMessagesNotifierProvider(widget.chatId).notifier,
    );

    return messagesAsync.when(
      data: (messages) {
        return ValueListenableBuilder<List<MessageModel>>(
          valueListenable: widget.pendingMessages,
          builder: (context, pendingMessagesList, child) {
            final allMessagesMap = <String, MessageModel>{};

            for (final msg in messages) {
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

            if (messages.isNotEmpty) {
              final currentUserId = FirebaseAuth.instance.currentUser!.uid;
              final hasUnreadMessages = messages.any(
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

            if (allMessages.isEmpty) {
              return const Center(
                child: Text(
                  "No messages yet. Start conversation!",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return ListView.builder(
              reverse: true,
              controller: widget.scrollController,
              itemCount: allMessages.length + (notifier.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == allMessages.length) {
                  return const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: MessageSkeleton(),
                  );
                }

                final message = allMessages[index];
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
                            color: Colors.black54,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else if (isCall)
                      CallHistory(
                        isMe: isMe,
                        otherUser: widget.otherUser,
                        message: message,
                        isMissed: isMissed,
                        isVideo: isVideo,
                      )
                    else
                      MessageAndImageDisplay(
                        isMe: isMe,
                        otherUser: widget.otherUser,
                        message: message,
                        chatId: widget.chatId,
                        chat: widget.chat,
                      ),
                  ],
                );
              },
            );
          },
        );
      },
      error: (error, stackTrace) => Center(child: Text("Error: $error")),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}
