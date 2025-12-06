import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class GroupInfoScreen extends ConsumerStatefulWidget {
  final String chatId;
  const GroupInfoScreen({super.key, required this.chatId});

  @override
  ConsumerState<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends ConsumerState<GroupInfoScreen> {
  Future<void> _updateGroupPhoto(ChatModel chat) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      try {
        await ref
            .read(chatServiceProvider)
            .updateGroupInfo(widget.chatId, groupPhoto: File(pickedFile.path));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error updating photo: $e')));
        }
      }
    }
  }

  Future<void> _updateGroupName(ChatModel chat) async {
    final controller = TextEditingController(text: chat.groupName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Group Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter new name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && newName != chat.groupName) {
      try {
        await ref
            .read(chatServiceProvider)
            .updateGroupInfo(widget.chatId, groupName: newName);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error updating name: $e')));
        }
      }
    }
  }

  Future<void> _leaveGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content: const Text('Are you sure you want to leave this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(chatServiceProvider).leaveGroup(widget.chatId);
        if (mounted) {
          context.go(Routes.main);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error leaving group: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(chatProvider(widget.chatId));
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Group Info')),
      body: chatAsync.when(
        data: (chat) {
          if (chat == null) return const Center(child: Text('Chat not found'));
          final isAdmin = chat.admins.contains(currentUser?.uid);

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: isAdmin ? () => _updateGroupPhoto(chat) : null,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage:
                            chat.groupPhoto != null &&
                                chat.groupPhoto!.isNotEmpty
                            ? CachedNetworkImageProvider(chat.groupPhoto!)
                            : null,
                        child: chat.groupPhoto == null
                            ? const Icon(Icons.group, size: 50)
                            : null,
                      ),
                      if (isAdmin)
                        const Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.blue,
                            child: Icon(
                              Icons.edit,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      chat.groupName ?? 'Group',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isAdmin)
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _updateGroupName(chat),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(),
                ListTile(
                  title: Text('${chat.participants.length} Members'),
                  trailing: isAdmin
                      ? IconButton(
                          icon: const Icon(Icons.person_add),
                          onPressed: () {
                            context.push(
                              Routes.addMembers,
                              extra: {
                                'chatId': widget.chatId,
                                'existingMemberIds': chat.participants,
                              },
                            );
                          },
                        )
                      : null,
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: chat.participants.length,
                  itemBuilder: (context, index) {
                    final userId = chat.participants[index];
                    return FutureBuilder<UserModel?>(
                      future: ref.read(chatServiceProvider).getUser(userId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        final user = snapshot.data!;
                        final isUserAdmin = chat.admins.contains(user.uid);

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: user.photoURL != null
                                ? CachedNetworkImageProvider(user.photoURL!)
                                : null,
                            child: user.photoURL == null
                                ? Text(user.name?[0] ?? 'U')
                                : null,
                          ),
                          title: Text(user.name ?? 'User'),
                          subtitle: isUserAdmin
                              ? const Text(
                                  'Admin',
                                  style: TextStyle(color: Colors.blue),
                                )
                              : null,
                          trailing: (isAdmin && user.uid != currentUser?.uid)
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(chatServiceProvider)
                                        .removeMember(widget.chatId, user.uid!);
                                  },
                                )
                              : null,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: _leaveGroup,
                  child: const Text(
                    'Leave Group',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
