import 'dart:math' as math;
import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_status_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/story_provider.dart';
import 'package:chatapp_flutter/features/chat/providers/user_profile_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/request_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/story_view_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/add_story_screen.dart';
import 'package:chatapp_flutter/utils/get_other_users.dart';
import 'package:chatapp_flutter/utils/navigation_helper.dart';
import 'package:chatapp_flutter/utils/time_format.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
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
        title: Text(
          'YONTALK',
          style: GoogleFonts.montserrat(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: Colors.black87,
          ),
        ),
        actions: [
          // Edit button
          IconButton(
            onPressed: () {
              // TODO: xử lý khi bấm edit
            },
            padding: EdgeInsets.only(left: 20, bottom: 2),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            icon: const Icon(Ionicons.create_outline, size: 25),
            tooltip: 'Edit',
          ),
          if (requestCount > 0)
            IconButton(
              onPressed: () => NavigationHelper.push(context, RequestScreen()),
              tooltip: "Pending Requests",
              icon: Stack(
                children: [
                  Icon(Ionicons.notifications_outline, size: 25),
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
      body: Column(
        children: [
          // Search bar section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search here...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey[400],
                  size: 22,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.grey[400],
                          size: 20,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : Icon(Icons.mic, color: Colors.grey[400], size: 22),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
              ),
            ),
          ),

          // Stories section
          Container(
            color: Colors.white,
            height: 100,
            child: Consumer(
              builder: (context, ref, _) {
                final storiesAsync = ref.watch(storiesProvider);
                final myStoriesAsync = ref.watch(myStoriesProvider);

                return storiesAsync.when(
                  data: (stories) {
                    final myStories = myStoriesAsync.value ?? [];

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      itemCount: 1 + stories.length, // +1 for add story button
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // Add Story Button
                          return _buildAddStoryButton(myStories);
                        }

                        final userStory = stories[index - 1];
                        final currentUserId =
                            FirebaseAuth.instance.currentUser!.uid;
                        final hasUnviewed = userStory.hasUnviewedStories(
                          currentUserId,
                        );

                        return _buildStoryAvatar(
                          userName: userStory.userName,
                          photoUrl: userStory.userPhotoUrl,
                          hasUnviewed: hasUnviewed,
                          onTap: () {
                            NavigationHelper.push(
                              context,
                              StoryViewScreen(userStories: userStory),
                            );
                          },
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox(),
                );
              },
            ),
          ),

          // Chat list
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: chats.when(
                data: (chatsList) {
                  if (chatsList.isEmpty && _searchQuery.isEmpty) {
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
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Go to Users tab to send message requests",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: AlwaysScrollableScrollPhysics(),
                    itemCount: chatsList.length,
                    itemBuilder: (context, index) {
                      final chat = chatsList[index];
                      return FutureBuilder(
                        future: getOtherUser(chat.participants),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const SizedBox();

                          final otherUser = snapshot.data!;

                          // Filter based on search query
                          if (_searchQuery.isNotEmpty) {
                            final name = otherUser.name?.toLowerCase() ?? '';
                            final email = otherUser.email?.toLowerCase() ?? '';
                            final lastMessage = chat.lastMessage.toLowerCase();

                            if (!name.contains(_searchQuery) &&
                                !email.contains(_searchQuery) &&
                                !lastMessage.contains(_searchQuery)) {
                              return const SizedBox.shrink();
                            }
                          }

                          final currentUserId =
                              FirebaseAuth.instance.currentUser!.uid;
                          // count unread messages
                          final unreadCount =
                              chat.unreadCount[currentUserId] ?? 0;
                          // show unread highlight if other user has sent messages
                          final shouldShowUnread =
                              unreadCount > 0 &&
                              chat.lastSenderId != currentUserId;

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
                              ChatScreen(
                                chatId: chat.chatId,
                                otherUser: otherUser,
                              ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildAddStoryButton(List myStories) {
    return Consumer(
      builder: (context, ref, _) {
        final profileState = ref.watch(userProfileProvider);
        final userPhotoUrl = profileState.photoURL;
        final userName =
            profileState.name ??
            FirebaseAuth.instance.currentUser?.displayName ??
            'User';

        return GestureDetector(
          onTap: () {
            NavigationHelper.push(context, AddStoryScreen());
          },
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  painter: DashedCircleBorder(
                    color: Colors.grey[400]!,
                    strokeWidth: 2,
                    dashWidth: 5,
                    dashSpace: 3,
                  ),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: myStories.isEmpty
                        ? Icon(Icons.add, size: 30, color: Colors.grey[600])
                        : Stack(
                            children: [
                              ClipOval(
                                child: userPhotoUrl != null
                                    ? Image.network(
                                        userPhotoUrl,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.blue[200],
                                        child: Center(
                                          child: Text(
                                            userName.isNotEmpty
                                                ? userName
                                                      .substring(0, 1)
                                                      .toUpperCase()
                                                : 'U',
                                            style: TextStyle(
                                              fontSize: 24,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your Story',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStoryAvatar({
    required String userName,
    String? photoUrl,
    required bool hasUnviewed,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: hasUnviewed
                    ? LinearGradient(
                        colors: [Colors.purple, Colors.pink, Colors.orange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                border: !hasUnviewed
                    ? Border.all(color: Colors.grey[300]!, width: 2)
                    : null,
              ),
              padding: EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipOval(
                  child: photoUrl != null
                      ? Image.network(
                          photoUrl,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 60,
                          height: 60,
                          color: Colors.blue[200],
                          child: Center(
                            child: Text(
                              userName.isNotEmpty
                                  ? userName.substring(0, 1).toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
            SizedBox(height: 4),
            SizedBox(
              width: 70,
              child: Text(
                userName,
                style: TextStyle(fontSize: 12, color: Colors.black87),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for dashed circle border
class DashedCircleBorder extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  DashedCircleBorder({
    required this.color,
    this.strokeWidth = 2.0,
    this.dashWidth = 5.0,
    this.dashSpace = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final circumference = 2 * math.pi * radius;

    // Calculate how many dashes can fit evenly around the circle
    final totalDashSpace = dashWidth + dashSpace;
    final dashCount = (circumference / totalDashSpace).round();

    // Recalculate dash and space to fit evenly
    final adjustedTotalSpace = circumference / dashCount;
    final adjustedDashAngle = (dashWidth / circumference) * 2 * math.pi;
    final adjustedSpaceAngle =
        (adjustedTotalSpace / radius) - adjustedDashAngle;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * (adjustedDashAngle + adjustedSpaceAngle);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        adjustedDashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
