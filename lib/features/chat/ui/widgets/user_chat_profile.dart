import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserChatProfile extends StatelessWidget {
  final ChatScreen widget;
  const UserChatProfile({super.key, required this.widget});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final statusAsync = ref.watch(
          userStatusProvider(widget.otherUser.uid!),
        );

        return statusAsync.when(
          data: (isOnline) => Row(
            children: [
              CircleAvatar(
                backgroundImage: widget.otherUser.photoURL != null
                    ? NetworkImage(widget.otherUser.photoURL!)
                    : null,
                child: widget.otherUser.photoURL == null
                    ? Text(
                        widget.otherUser.name != null &&
                                widget.otherUser.name!.isNotEmpty
                            ? widget.otherUser.name![0].toLowerCase()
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
                      widget.otherUser.name!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.otherUser.email!,
                      style: TextStyle(fontSize: 13),
                    ),
                    // for typing indicator
                  ],
                ),
              ),
            ],
          ),
          loading: () => Text(widget.otherUser.name!),
          error: (error, stackTrace) => Text(widget.otherUser.name!),
        );
      },
    );
  }
}
