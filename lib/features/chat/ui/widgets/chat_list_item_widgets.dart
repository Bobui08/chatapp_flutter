import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/empty_chat_state.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

class ChatListView extends ConsumerWidget {
  final VoidCallback onRefresh;

  const ChatListView({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(chatsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        onRefresh();
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: chats.when(
        data: (chatsList) {
          if (chatsList.isEmpty) {
            return const EmptyChatState();
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: chatsList.length,
            itemBuilder: (context, index) {
              final chat = chatsList[index];

              // For group chats, otherUser will be null
              if (chat.isGroup) {
                return ChatListTile(chat: chat, otherUser: null);
              }

              // For 1-on-1 chats, fetch the other user
              return FutureBuilder(
                future: getOtherUser(chat.participants),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();

                  final otherUser = snapshot.data!;

                  return ChatListTile(chat: chat, otherUser: otherUser);
                },
              );
            },
          );
        },
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Error: $error"),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onRefresh, child: const Text("Retry")),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

/// Individual chat list tile with avatar, name, message preview, and unread badge
class ChatListTile extends ConsumerWidget {
  final ChatModel chat;
  final UserModel? otherUser;

  const ChatListTile({super.key, required this.chat, this.otherUser});

  void _deleteWithUndo(BuildContext context, WidgetRef ref) async {
    final chatService = ref.read(chatServiceProvider);
    bool isUndone = false;

    // Ẩn chat khỏi UI ngay lập tức
    ref.invalidate(chatsProvider);

    // Hiển thị Undo Snackbar
    final snackbar = SnackBar(
      content: Text(
        chat.isGroup
            ? 'Group "${chat.groupName}" deleted'
            : 'Chat with ${otherUser?.name ?? otherUser?.email ?? "User"} deleted',
      ),
      duration: const Duration(seconds: 4),
      backgroundColor: Colors.grey[800],
      action: SnackBarAction(
        label: 'UNDO',
        textColor: Colors.yellow,
        onPressed: () {
          isUndone = true;
          ref.invalidate(chatsProvider);
        },
      ),
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(snackbar);
    }

    await Future.delayed(const Duration(seconds: 4));

    if (!isUndone) {
      print('⏱️ 4 seconds passed, performing soft delete...');
      final result = await chatService.softDeleteChat(chat.chatId);

      if (result == 'success') {
        print('✅ Soft delete completed');
        // Refresh lại để đảm bảo UI đúng
        try {
          ref.invalidate(chatsProvider);
        } catch (e) {
          print('Could not refresh after soft delete: $e');
        }
      } else {
        print('❌ Soft delete failed: $result');
        ref.invalidate(chatsProvider);
      }
    } else {
      print('✅ User pressed UNDO, chat not deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const SizedBox.shrink();
    }

    final currentUserId = currentUser.uid;
    final unreadCount = chat.unreadCount[currentUserId] ?? 0;
    final shouldShowUnread =
        unreadCount > 0 && chat.lastSenderId != currentUserId;

    return Slidable(
      key: ValueKey(chat.chatId),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (context) {
              _deleteWithUndo(context, ref);
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: ListTile(
        leading: _buildAvatar(ref),
        title: Text(
          chat.isGroup
              ? (chat.groupName ?? 'Group Chat')
              : (otherUser?.name ?? otherUser?.email ?? 'User'),
          style: TextStyle(
            fontWeight: shouldShowUnread ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Consumer(
          builder: (context, ref, child) {
            final sharedPrefs = ref.watch(localStorageServiceProvider);
            final draft = sharedPrefs.getDraft(chat.chatId);

            // Check typing status
            final typingStatus = ref.watch(typingProvider(chat.chatId));
            bool isTyping = false;
            if (typingStatus.isNotEmpty) {
              isTyping = typingStatus.entries.any(
                (entry) => entry.key != currentUserId && entry.value,
              );
            }

            if (draft != null && draft.isNotEmpty) {
              return Text(
                'Draft: $draft',
                style: const TextStyle(
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            }

            if (isTyping) {
              return const Text(
                'Typing...',
                style: TextStyle(
                  color: Colors.green,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            }

            return Text(
              chat.lastMessage.isNotEmpty
                  ? chat.lastMessage
                  : "You can now start to chat",
              style: TextStyle(
                fontWeight: shouldShowUnread
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
        trailing: _buildTrailing(shouldShowUnread, unreadCount),
        onTap: () {
          FocusScope.of(context).unfocus();
          context.push(
            Routes.chat,
            extra: {'chatId': chat.chatId, 'otherUser': otherUser},
          );
        },
      ),
    );
  }

  Widget _buildAvatar(WidgetRef ref) {
    // For group chats, show group avatar
    if (chat.isGroup) {
      return CircleAvatar(
        backgroundImage: chat.groupPhoto != null && chat.groupPhoto!.isNotEmpty
            ? NetworkImage(chat.groupPhoto!)
            : null,
        child: chat.groupPhoto == null
            ? const Icon(Icons.group, size: 24)
            : null,
      );
    }

    // For 1-on-1 chats, show user avatar with status
    return Stack(
      children: [
        CircleAvatar(
          backgroundImage: otherUser?.photoURL != null
              ? NetworkImage(otherUser!.photoURL!)
              : null,
          child: otherUser?.photoURL == null
              ? Text(
                  otherUser?.name != null && otherUser!.name!.isNotEmpty
                      ? otherUser!.name![0].toLowerCase()
                      : 'U',
                )
              : null,
        ),
        // online/offline status
        if (otherUser != null)
          Positioned(
            bottom: 0,
            right: 2,
            child: Consumer(
              builder: (context, ref, _) {
                final statusAsync = ref.watch(
                  userStatusProvider(otherUser!.uid!),
                );
                return statusAsync.when(
                  data: (isOnline) {
                    return CircleAvatar(
                      radius: 5,
                      backgroundColor: isOnline ? Colors.green : Colors.grey,
                    );
                  },
                  error: (error, stackTrace) => const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTrailing(bool shouldShowUnread, int unreadCount) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          formatTime(chat.lastMessageTime),
          style: TextStyle(
            fontSize: 12,
            color: shouldShowUnread ? Colors.blue : Colors.grey,
          ),
        ),
        if (shouldShowUnread)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: Text(
              unreadCount.toString(),
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
