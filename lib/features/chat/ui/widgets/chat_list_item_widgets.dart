import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/model/chat_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/empty_chat_state.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

/// Chat list view with pull-to-refresh functionality
class ChatListView extends ConsumerWidget {
  final String searchQuery;
  final VoidCallback onRefresh;

  const ChatListView({
    super.key,
    required this.searchQuery,
    required this.onRefresh,
  });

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
          if (chatsList.isEmpty && searchQuery.isEmpty) {
            return const EmptyChatState();
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: chatsList.length,
            itemBuilder: (context, index) {
              final chat = chatsList[index];
              return FutureBuilder(
                future: getOtherUser(chat.participants),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();

                  final otherUser = snapshot.data!;

                  // Filter based on search query
                  if (searchQuery.isNotEmpty) {
                    final name = otherUser.name?.toLowerCase() ?? '';
                    final email = otherUser.email?.toLowerCase() ?? '';
                    final lastMessage = chat.lastMessage.toLowerCase();

                    if (!name.contains(searchQuery) &&
                        !email.contains(searchQuery) &&
                        !lastMessage.contains(searchQuery)) {
                      return const SizedBox.shrink();
                    }
                  }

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
  final UserModel otherUser;

  const ChatListTile({super.key, required this.chat, required this.otherUser});

  Future<void> _showDeleteConfirmDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Chat'),
          content: Text(
            'Are you sure you want to delete this chat with ${otherUser.name ?? otherUser.email}?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await _deleteChat(context, ref);
    }
  }

  Future<void> _deleteChat(BuildContext context, WidgetRef ref) async {
    try {
      // Show loading indicator
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deleting chat...'),
            duration: Duration(seconds: 1),
          ),
        );
      }

      final chatService = ChatService();
      final result = await chatService.unfriendUser(
        chat.chatId,
        otherUser.uid!,
      );

      if (result == 'success') {
        // Refresh the chats list
        ref.invalidate(chatsProvider);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chat deleted successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete chat: $result'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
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
            onPressed: (context) => _showDeleteConfirmDialog(context, ref),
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
          otherUser.name ?? otherUser.email ?? 'User',
          style: TextStyle(
            fontWeight: shouldShowUnread ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          chat.lastMessage.isNotEmpty
              ? chat.lastMessage
              : "You can now start to chat",
          style: TextStyle(
            fontWeight: shouldShowUnread ? FontWeight.bold : FontWeight.normal,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: _buildTrailing(shouldShowUnread, unreadCount),
        onTap: () => NavigationHelper.push(
          context,
          ChatScreen(chatId: chat.chatId, otherUser: otherUser),
        ),
      ),
    );
  }

  Widget _buildAvatar(WidgetRef ref) {
    return Stack(
      children: [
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
        // online/offline status
        Positioned(
          bottom: 0,
          right: 2,
          child: Consumer(
            builder: (context, ref, _) {
              final statusAsync = ref.watch(userStatusProvider(otherUser.uid!));
              return statusAsync.when(
                data: (isOnline) {
                  return CircleAvatar(
                    radius: 5,
                    backgroundColor: isOnline ? Colors.green : Colors.grey,
                  );
                },
                error: (error, stackTrace) => Text(otherUser.email!),
                loading: () => Text(otherUser.email!),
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
