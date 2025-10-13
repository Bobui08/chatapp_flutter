import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_list_tile.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/empty_chat_state.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
