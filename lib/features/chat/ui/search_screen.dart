import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';

import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  bool _isEditingRecent = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  Future<void> _onUserTapped(UserModel user) async {
    if (user.uid == null) return;

    await ref.read(localStorageServiceProvider).addRecentSearchUser(user);

    final chats = ref.read(chatsProvider).valueOrNull ?? [];
    String existingChatId = '';

    for (final chat in chats) {
      if (chat.participants.contains(user.uid)) {
        existingChatId = chat.chatId;
        break;
      }
    }

    _searchController.clear();
    _searchFocusNode.unfocus();

    if (mounted) {
      await context.push(
        Routes.chat,
        extra: {'chatId': existingChatId, 'otherUser': user},
      );

      setState(() {
        _searchQuery = '';
        _searchController.clear();
      });
      // Clear search results
    }
  }

  @override
  Widget build(BuildContext context) {
    final sharedPrefs = ref.watch(localStorageServiceProvider);
    final recentUsers = sharedPrefs.getRecentSearchUsers();
    final allUsersAsync = ref.watch(usersProvider);
    final chatsAsync = ref.watch(chatsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onChanged: _onSearchChanged,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: 'Search...',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: InputBorder.none,
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
          ),
        ),
      ),
      body: _searchQuery.isEmpty
          ? _buildDefaultView(recentUsers, chatsAsync, sharedPrefs)
          : _buildSearchResults(allUsersAsync),
    );
  }

  Widget _buildSearchResults(AsyncValue<List<UserModel>> usersAsync) {
    return usersAsync.when(
      data: (users) {
        final filteredUsers = users.where((user) {
          final name = user.name?.toLowerCase() ?? '';
          final email = user.email?.toLowerCase() ?? '';
          final query = _searchQuery.toLowerCase();
          return name.contains(query) || email.contains(query);
        }).toList();

        if (filteredUsers.isEmpty) {
          return const Center(
            child: Text(
              'No results found',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredUsers.length,
          itemBuilder: (context, index) {
            final user = filteredUsers[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: user.photoURL != null
                    ? CachedNetworkImageProvider(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? Text(user.name?[0] ?? 'U')
                    : null,
              ),
              title: Text(
                user.name ?? 'User',
                style: const TextStyle(color: Colors.black),
              ),
              subtitle: Text(
                user.email ?? '',
                style: TextStyle(color: Colors.grey[600]),
              ),
              onTap: () => _onUserTapped(user),
            );
          },
        );
      },
      error: (error, _) => Center(child: Text('Error: $error')),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildDefaultView(
    List<UserModel> recentUsers,
    AsyncValue<List<dynamic>> chatsAsync,
    LocalStorageService sharedPrefs,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recentUsers.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent searches',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isEditingRecent = !_isEditingRecent;
                      });
                    },
                    child: Text(
                      _isEditingRecent ? 'Done' : 'Edit',
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: recentUsers.length,
                itemBuilder: (context, index) {
                  final user = recentUsers[index];
                  return _buildRecentUserItem(user, sharedPrefs);
                },
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Suggested',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          chatsAsync.when(
            data: (chats) {
              if (chats.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'No suggestions yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  return FutureBuilder(
                    future: getOtherUser(chat.participants),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox.shrink();
                      final otherUser = snapshot.data!;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: otherUser.photoURL != null
                              ? CachedNetworkImageProvider(otherUser.photoURL!)
                              : null,
                          child: otherUser.photoURL == null
                              ? Text(otherUser.name?[0] ?? 'U')
                              : null,
                        ),
                        title: Text(
                          otherUser.name ?? 'User',
                          style: const TextStyle(color: Colors.black),
                        ),
                        onTap: () => _onUserTapped(otherUser),
                      );
                    },
                  );
                },
              );
            },
            error: (_, __) => const SizedBox.shrink(),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentUserItem(UserModel user, LocalStorageService sharedPrefs) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () async {
            if (_isEditingRecent) {
              return;
            } else {
              _onUserTapped(user);
            }
          },
          child: Container(
            width: 70,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: user.photoURL != null
                      ? CachedNetworkImageProvider(user.photoURL!)
                      : null,
                  child: user.photoURL == null
                      ? Text(user.name?[0] ?? 'U')
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  user.name ?? 'User',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        if (_isEditingRecent)
          Positioned(
            top: 0,
            right: 8,
            child: GestureDetector(
              onTap: () async {
                await sharedPrefs.removeRecentSearchUser(user.uid!);
                setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
