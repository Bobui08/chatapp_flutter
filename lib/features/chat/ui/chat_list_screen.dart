import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_list_widgets.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/chat_list_item_widgets.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/story_widgets.dart';
import 'package:chatapp_flutter/features/chat/ui/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  @override
  void initState() {
    //  when screen loads, refresh chat and request providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(requestsProvider);
      ref.invalidate(chatsProvider);
    });
    super.initState();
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
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.grey[400], size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Search here...',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const StoriesSection(),
          Expanded(child: ChatListView(onRefresh: _onRefresh)),
        ],
      ),
    );
  }
}
