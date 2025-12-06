import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/dot_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserChatProfile extends StatelessWidget {
  final ChatScreen widget;
  const UserChatProfile({super.key, required this.widget});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        if (widget.otherUser == null) {
          return const SizedBox.shrink();
        }

        final statusAsync = ref.watch(
          userStatusProvider(widget.otherUser!.uid!),
        );
        final typingStatus = ref.watch(typingProvider(widget.chatId));
        final isOtherUserTyping = typingStatus[widget.otherUser!.uid!] ?? false;

        return statusAsync.when(
          data: (isOnline) => Row(
            children: [
              CircleAvatar(
                backgroundImage: widget.otherUser!.photoURL != null
                    ? NetworkImage(widget.otherUser!.photoURL!)
                    : null,
                child: widget.otherUser!.photoURL == null
                    ? Text(
                        widget.otherUser!.name != null &&
                                widget.otherUser!.name!.isNotEmpty
                            ? widget.otherUser!.name![0].toLowerCase()
                            : 'U',
                      )
                    : null,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUser!.name ?? 'User',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.otherUser!.email ?? '',
                      style: const TextStyle(fontSize: 13),
                    ),
                    // for typing indicator
                    if (isOtherUserTyping)
                      Row(
                        children: [
                          Text(
                            'Typing',
                            style: TextStyle(
                              color: Colors.blue[600],
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 4),
                          ThreeDots(),
                        ],
                      )
                    else if (isOnline)
                      Text(
                        'Online',
                        style: TextStyle(color: Colors.green, fontSize: 13),
                      )
                    else
                      Text(
                        'Offline',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                  ],
                ),
              ),
            ],
          ),
          loading: () => Text(widget.otherUser!.name ?? 'User'),
          error: (error, stackTrace) => Text(widget.otherUser!.name ?? 'User'),
        );
      },
    );
  }
}
