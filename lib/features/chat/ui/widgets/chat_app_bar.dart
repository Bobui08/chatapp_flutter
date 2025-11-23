import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';

import 'package:chatapp_flutter/features/chat/ui/widgets/video_audio_call_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Custom AppBar for chat screen
class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String chatId;
  final UserModel otherUser;

  const ChatAppBar({super.key, required this.chatId, required this.otherUser});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(userStatusProvider(otherUser.uid!));
    final typingStatus = ref.watch(typingProvider(chatId));
    final isOtherUserTyping = typingStatus[otherUser.uid!] ?? false;

    return AppBar(
      forceMaterialTransparency: true,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: statusAsync.when(
        data: (isOnline) => Row(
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.name!,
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
        loading: () => Row(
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.name!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Loading...',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        error: (error, stack) => Row(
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.name!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Offline',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        // video call
        actionButton(
          context,
          ref,
          true,
          otherUser.uid!,
          otherUser.name!,
          chatId,
        ),
        const SizedBox(width: 10),
        // audio call
        actionButton(
          context,
          ref,
          false,
          otherUser.uid!,
          otherUser.name!,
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
                    "Are you sure you want to unfriend ${otherUser.name}",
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
                    .unfriendUser(chatId, otherUser.uid!);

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
    );
  }
}
