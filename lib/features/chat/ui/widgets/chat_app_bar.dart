import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/routing/routes.dart';

import 'package:chatapp_flutter/features/chat/ui/widgets/video_audio_call_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String chatId;
  final UserModel? otherUser;

  const ChatAppBar({super.key, required this.chatId, this.otherUser});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatAsync = ref.watch(chatProvider(chatId));

    return AppBar(
      forceMaterialTransparency: true,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.pop(),
      ),
      title: chatAsync.when(
        data: (chat) {
          if (chat != null && chat.isGroup) {
            // GROUP CHAT VIEW
            final typingStatus = ref.watch(typingProvider(chatId));
            final currentUserId = FirebaseAuth.instance.currentUser?.uid;
            final isSomeoneTyping = typingStatus.entries.any(
              (entry) => entry.key != currentUserId && entry.value,
            );

            return InkWell(
              onTap: () {
                context.push(Routes.groupInfo, extra: {'chatId': chatId});
              },
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundImage:
                        chat.groupPhoto != null && chat.groupPhoto!.isNotEmpty
                        ? CachedNetworkImageProvider(chat.groupPhoto!)
                        : null,
                    child: chat.groupPhoto == null
                        ? const Icon(Icons.group)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chat.groupName ?? 'Group Chat',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          isSomeoneTyping
                              ? 'Someone is typing...'
                              : '${chat.participants.length} members',
                          style: TextStyle(
                            fontSize: 12,
                            color: isSomeoneTyping ? Colors.green : Colors.grey,
                            fontStyle: isSomeoneTyping
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            final targetUser = otherUser;
            if (targetUser == null) {
              return const Text('Chat');
            }

            final statusAsync = ref.watch(userStatusProvider(targetUser.uid!));
            final typingStatus = ref.watch(typingProvider(chatId));
            final isOtherUserTyping = typingStatus[targetUser.uid!] ?? false;

            return statusAsync.when(
              data: (isOnline) => Row(
                children: [
                  CircleAvatar(
                    backgroundImage: targetUser.photoURL != null
                        ? NetworkImage(targetUser.photoURL!)
                        : null,
                    child: targetUser.photoURL == null
                        ? Text(
                            targetUser.name != null &&
                                    targetUser.name!.isNotEmpty
                                ? targetUser.name![0].toLowerCase()
                                : 'U',
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          targetUser.name ?? 'User',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isOtherUserTyping
                              ? 'typing...'
                              : isOnline
                              ? 'Online'
                              : 'Offline',
                          style: TextStyle(
                            fontSize: 12,
                            color: isOtherUserTyping
                                ? Colors.green
                                : isOnline
                                ? Colors.green
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => const Text('Loading...'),
              error: (_, __) => const Text('Error'),
            );
          }
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      ),
      actions: [
        if (otherUser != null) ...[
          // video call
          actionButton(
            context,
            ref,
            true,
            otherUser!.uid!,
            otherUser!.name!,
            chatId,
          ),
          const SizedBox(width: 10),
          // audio call
          actionButton(
            context,
            ref,
            false,
            otherUser!.uid!,
            otherUser!.name!,
            chatId,
          ),
          const SizedBox(width: 2),
          // popup menu -> unfriend option
          PopupMenuButton(
            onSelected: (value) async {
              if (value == 'unfriend') {
                final result = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Unfriend user"),
                    content: Text(
                      "Are you sure you want to unfriend ${otherUser!.name}",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Unfriend"),
                      ),
                    ],
                  ),
                );
                if (result == true && context.mounted) {
                  final unfriendResult = await ref
                      .read(chatServiceProvider)
                      .unfriendUser(chatId, otherUser!.uid!);

                  if (unfriendResult == 'success' && context.mounted) {
                    showAppSnackbar(
                      context: context,
                      type: SnackbarType.success,
                      description: "Your friendship is disconnect",
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'unfriend', child: Text("Unfriend")),
            ],
          ),
        ],
      ],
    );
  }
}
