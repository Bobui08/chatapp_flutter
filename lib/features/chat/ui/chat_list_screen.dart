import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/request_screen.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
    final chats = ref.watch(chatsProvider);
    // count pending requests
    final requestCount = pendingRequests.when(
      data: (requests) => requests.length,
      error: (error, stackTrace) => 0,
      loading: () => 0,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text("Chats", style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          if (requestCount > 0)
            IconButton(
              onPressed: () => NavigationHelper.push(context, RequestScreen()),
              tooltip: "Pending Requests",
              icon: Stack(
                children: [
                  Icon(Icons.notifications, size: 25),
                  Positioned(
                    right: 0,
                    top: -4,
                    child: Container(
                      padding: EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        requestCount.toString(),
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      // pull to refresh + chat list display
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: chats.when(
          data: (chats) {
            if (chats.isEmpty) {
              return ListView(
                physics: AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 200),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          "No chats found",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Go to Users tab to send message requests",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return ListView.builder(
              physics: AlwaysScrollableScrollPhysics(),
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                return FutureBuilder(
                  future: getOtherUser(chat.participants),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();

                    final otherUser = snapshot.data!;
                    final currentUserId =
                        FirebaseAuth.instance.currentUser!.uid;
                    // count unread messages
                    final unreadCount = chat.unreadCount[currentUserId] ?? 0;
                    // show unread highlight if other user has sent messages
                    final shouldShowUnread =
                        unreadCount > 0 && chat.lastSenderId != currentUserId;

                    return ListTile(
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            backgroundImage: otherUser.photoURL != null
                                ? NetworkImage(otherUser.photoURL!)
                                : null,
                            child: otherUser.photoURL == null
                                ? Text(
                                    otherUser.name != null &&
                                            otherUser.name!.isNotEmpty
                                        ? otherUser.name![0].toLowerCase()
                                        : 'U',
                                  )
                                : null,
                          ),
                          // online/offline status
                          Positioned(
                            bottom: 0,
                            right: 2,
                            child: Consumer(
                              builder: (context, ref, _) {
                                final statusAsync = ref.watch(
                                  userStatusProvider(otherUser.uid!),
                                );
                                return statusAsync.when(
                                  data: (isOnline) {
                                    return CircleAvatar(
                                      radius: 5,
                                      backgroundColor: isOnline
                                          ? Colors.green
                                          : Colors.grey,
                                    );
                                  },
                                  error: (error, stackTrace) =>
                                      Text(otherUser.email!),
                                  loading: () => Text(otherUser.email!),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      // name user
                      title: Text(
                        otherUser.name ?? otherUser.email ?? 'User',
                        style: TextStyle(
                          fontWeight: shouldShowUnread
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        chat.lastMessage.isNotEmpty
                            ? chat.lastMessage
                            : "You can now start to chat",
                        style: TextStyle(
                          fontWeight: shouldShowUnread
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formatTime(chat.lastMessageTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: shouldShowUnread
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                          ),
                          if (shouldShowUnread)
                            Container(
                              margin: EdgeInsets.only(top: 4),
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                unreadCount.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      onTap: () => NavigationHelper.push(
                        context,
                        ChatScreen(chatId: chat.chatId, otherUser: otherUser),
                      ),
                    );
                  },
                );
              },
            );
          },
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Error: $error"),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _onRefresh(),
                  child: Text("Retry"),
                ),
              ],
            ),
          ),
          loading: () => Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
