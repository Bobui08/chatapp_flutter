import 'package:chatapp_flutter/features/call-history/providers/call_history_provider.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/utils/chat_id.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:chatapp_flutter/main.dart';

class NewCallBottomSheet extends ConsumerStatefulWidget {
  const NewCallBottomSheet({super.key});

  @override
  ConsumerState<NewCallBottomSheet> createState() => _NewCallBottomSheetState();
}

class _NewCallBottomSheetState extends ConsumerState<NewCallBottomSheet> {
  String _searchQuery = '';

  void _makeCall(UserModel user, bool isVideo) {
    final userId = user.uid;
    if (userId == null || userId.isEmpty) return;

    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    // Generate proper chatId with both user IDs
    final chatId = generateChatID(currentUserId, userId);

    // Set current chat ID for call history tracking
    setCurrentChatId(chatId, isVideo: isVideo);

    ZegoUIKitPrebuiltCallInvitationService().send(
      invitees: [ZegoCallUser(userId, user.name ?? 'Unknown')],
      isVideoCall: isVideo,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersForCallProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Call',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF667eea)),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),

          Divider(height: 1),

          // Users list
          Expanded(
            child: usersAsync.when(
              data: (users) {
                final filteredUsers = _searchQuery.isEmpty
                    ? users
                    : users
                          .where(
                            (user) =>
                                user.name?.toLowerCase().contains(
                                  _searchQuery,
                                ) ??
                                false,
                          )
                          .toList();

                if (filteredUsers.isEmpty) {
                  return Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    return _buildUserItem(user);
                  },
                );
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('Error loading users')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserItem(UserModel user) {
    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.photoURL != null
            ? NetworkImage(user.photoURL!)
            : null,
        child: user.photoURL == null
            ? Text(
                user.name?.substring(0, 1).toUpperCase() ?? 'U',
                style: TextStyle(fontWeight: FontWeight.bold),
              )
            : null,
      ),
      title: Text(
        user.name ?? 'Unknown',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        user.email ?? '',
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Video call button
          IconButton(
            onPressed: () => _makeCall(user, true),
            icon: Icon(Icons.videocam, color: Colors.green),
            tooltip: 'Video Call',
          ),
          // Audio call button
          IconButton(
            onPressed: () => _makeCall(user, false),
            icon: Icon(Icons.phone, color: Colors.blue),
            tooltip: 'Audio Call',
          ),
        ],
      ),
    );
  }
}
