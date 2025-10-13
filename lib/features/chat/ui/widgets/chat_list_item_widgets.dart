import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/model/chat_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/empty_chat_state.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final unreadCount = chat.unreadCount[currentUserId] ?? 0;
    final shouldShowUnread =
        unreadCount > 0 && chat.lastSenderId != currentUserId;

    return ListTile(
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
