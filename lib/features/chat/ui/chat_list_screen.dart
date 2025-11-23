import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_list_widgets.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_list_item_widgets.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/story_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void initState() {
    //  when screen loads, refresh chat and request providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(requestsProvider);
      ref.invalidate(chatsProvider);
    });
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    // clear friendship cache before refreshing
    ref.invalidate(requestsProvider);
    ref.invalidate(chatsProvider);
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final pendingRequests = ref.watch(requestsProvider);
    final requestCount = pendingRequests.when(
      data: (requests) => requests.length,
      error: (error, stackTrace) => 0,
      loading: () => 0,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: ChatListAppBar(requestCount: requestCount),
      body: Column(
        children: [
          ChatSearchBar(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
            onClear: () {
              _searchController.clear();
              _searchFocusNode.unfocus();
              setState(() {
                _searchQuery = '';
              });
            },
            searchQuery: _searchQuery,
          ),
          const StoriesSection(),
          Expanded(
            child: ChatListView(
              searchQuery: _searchQuery,
              onRefresh: _onRefresh,
            ),
          ),
        ],
      ),
    );
  }
}
