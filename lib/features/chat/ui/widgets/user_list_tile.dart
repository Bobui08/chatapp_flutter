import 'package:chatapp_flutter/common/ui/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/features/chat/model/user_list_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/user_list_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UserListTile extends ConsumerWidget {
  final UserModel user;
  const UserListTile({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userListProvider(user));
    final notifier = ref.read(userListProvider(user).notifier);

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: user.photoURL != null
            ? NetworkImage(user.photoURL!)
            : null,
        child: user.photoURL == null
            ? Text(
                user.name != null && user.name!.isNotEmpty
                    ? user.name![0].toLowerCase()
                    : '',
              )
            : null,
      ),
      title: Text(user.name!, maxLines: 1, overflow: TextOverflow.ellipsis),
      //  show online/offline
      subtitle: Consumer(
        builder: (context, ref, _) {
          final statusAsync = ref.watch(userStatusProvider(user.uid!));
          return statusAsync.when(
            data: (isOnline) {
              return Text(
                isOnline ? 'Online' : 'Offline',
                style: TextStyle(color: isOnline ? Colors.green : Colors.grey),
              );
            },
            error: (error, stackTrace) => Text(user.email!),
            loading: () => Text(user.email!),
          );
        },
      ),
      // right side button (chat, add friend, accept request, cancel request, remove friend)
      trailing: _buildTrailingWidget(context, ref, state, notifier),
    );
  }

  Widget _buildTrailingWidget(
    BuildContext context,
    WidgetRef ref,
    UserListTileState state,
    UserListNotifier notifier,
  ) {
    if (state.isLoading) {
      // show loading
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    // already friends -> show "chat" button
    if (state.areFriends) {
      return MaterialButton(
        onPressed: () => _navigateToChat(context),
        color: Colors.green,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: buttonName(Icons.chat, 'Chat'),
      );
    }
    // current user sent the request -> show "Pending"
    if (state.requestStatus == "pending") {
      if (state.isRequestSender) {
        return ElevatedButton(
          onPressed: null,
          child: SizedBox(
            width: 110,
            height: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pending_actions, color: Colors.black, size: 18),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Pending',
                    style: TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // current user received the request -> show accept button
        return MaterialButton(
          color: Colors.orange,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          onPressed: () async {
            final result = await notifier.acceptRequest();
            if (result == 'success' && context.mounted) {
              showAppSnackbar(
                context: context,
                type: SnackbarType.success,
                description: 'Request Accept!',
              );
            } else {
              if (context.mounted) {
                showAppSnackbar(
                  context: context,
                  type: SnackbarType.error,
                  description: 'Failed: $result',
                );
              }
            }
          },
          child: buttonName(Icons.done, 'Accept'),
        );
      }
    }

    // Default if not friends -> show 'add friend' button
    return MaterialButton(
      color: Colors.blueAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onPressed: () async {
        final result = await notifier.sendRequest();
        if (result == 'success' && context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.success,
            description: 'Request Sent!',
          );
        } else {
          if (context.mounted) {
            showAppSnackbar(
              context: context,
              type: SnackbarType.error,
              description: 'Failed: $result',
            );
          }
        }
      },
      child: buttonName(Icons.person, 'Add Friend'),
    );
  }

  SizedBox buttonName(IconData icon, String name) {
    return SizedBox(
      width: 110,
      height: 32,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          SizedBox(width: 4),
          Flexible(
            child: Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Navigator to chat screen when "Chat button clicked"
  Future<void> _navigateToChat(BuildContext context) async {
    try {
      final chatService = ChatService();

      // Sử dụng getOrCreateNewConversation để tạo conversation mới nếu cái cũ đã bị soft delete
      final chatId = await chatService.getOrCreateNewConversation(user.uid!);

      if (chatId.isEmpty) {
        if (context.mounted) {
          showAppSnackbar(
            context: context,
            type: SnackbarType.error,
            description: 'Failed to create conversation',
          );
        }
        return;
      }

      if (context.mounted) {
        context.push(
          Routes.chat,
          extra: {
            'chatId': chatId,
            'otherUser': user,
          },
        );
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: 'Error: $e',
        );
      }
    }
  }
}
