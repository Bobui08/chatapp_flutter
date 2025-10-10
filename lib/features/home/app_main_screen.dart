import 'package:chatapp_flutter/features/chat/ui/chat_list_screen.dart';
import 'package:chatapp_flutter/features/call-history/ui/call_history_screen.dart';
import 'package:chatapp_flutter/features/profile/ui/profile_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/user_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class AppMainScreen extends StatefulWidget {
  const AppMainScreen({super.key});

  @override
  State<AppMainScreen> createState() => _AppMainScreenState();
}

class _AppMainScreenState extends State<AppMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    ChatListScreen(),
    CallHistoryScreen(),
    UserListScreen(),
    ProfileScreen(),
  ];

  Widget _buildNavItem(
    IconData icon,
    int index,
    String tooltip, {
    double? iconSize,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: Container(
          height: 80,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: iconSize ?? 28,
            color: isSelected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      backgroundColor: Colors.grey.shade50,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 0.0),
        child: ClipRRect(
          // borderRadius: const BorderRadius.only(
          //   topLeft: Radius.circular(35),
          //   topRight: Radius.circular(35),
          // ),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Color(0xFF1E252D),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  Ionicons.chatbubble_ellipses_outline,
                  0,
                  "Chats",
                  iconSize: 22,
                ),
                _buildNavItem(Ionicons.videocam_outline, 1, "Calls"),
                _buildNavItem(Ionicons.people_outline, 2, "Users"),
                _buildNavItem(Ionicons.person_circle_outline, 3, "Profile"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
