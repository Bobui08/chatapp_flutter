import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AddMembersScreen extends ConsumerStatefulWidget {
  final String chatId;
  final List<String> existingMemberIds;

  const AddMembersScreen({
    super.key,
    required this.chatId,
    required this.existingMemberIds,
  });

  @override
  ConsumerState<AddMembersScreen> createState() => _AddMembersScreenState();
}

class _AddMembersScreenState extends ConsumerState<AddMembersScreen> {
  final Set<String> _selectedUserIds = {};
  bool _isAdding = false;

  Future<void> _addMembers() async {
    if (_selectedUserIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one member')),
      );
      return;
    }

    setState(() => _isAdding = true);

    try {
      await ref
          .read(chatServiceProvider)
          .addMembers(widget.chatId, _selectedUserIds.toList());

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${_selectedUserIds.length} member(s)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding members: $e')));
      }
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Members'),
        actions: [
          if (_selectedUserIds.isNotEmpty)
            TextButton(
              onPressed: _isAdding ? null : _addMembers,
              child: _isAdding
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      'Add (${_selectedUserIds.length})',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
        ],
      ),
      body: usersAsync.when(
        data: (users) {
          // Filter out users who are already members
          final availableUsers = users
              .where((user) => !widget.existingMemberIds.contains(user.uid))
              .toList();

          if (availableUsers.isEmpty) {
            return const Center(child: Text('No users available to add'));
          }

          return ListView.builder(
            itemCount: availableUsers.length,
            itemBuilder: (context, index) {
              final user = availableUsers[index];
              final isSelected = _selectedUserIds.contains(user.uid);

              return CheckboxListTile(
                value: isSelected,
                onChanged: (bool? selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedUserIds.add(user.uid!);
                    } else {
                      _selectedUserIds.remove(user.uid);
                    }
                  });
                },
                secondary: CircleAvatar(
                  backgroundImage: user.photoURL != null
                      ? CachedNetworkImageProvider(user.photoURL!)
                      : null,
                  child: user.photoURL == null
                      ? Text(user.name?[0] ?? 'U')
                      : null,
                ),
                title: Text(user.name ?? 'User'),
                subtitle: Text(user.email ?? ''),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
