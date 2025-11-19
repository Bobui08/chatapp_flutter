import 'package:chatapp_flutter/common/ui/animations/liquid_highlight.dart';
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

class _AppMainScreenState extends State<AppMainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _previousIndex = 0;
  late AnimationController _animationController;
  late final List<Widget> _screens;

  final List<IconData> _icons = [
    Ionicons.chatbubble_ellipses_outline,
    Ionicons.videocam_outline,
    Ionicons.people_outline,
    Ionicons.person_circle_outline,
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );
    
    _screens = [
      ChatListScreen(),
      CallHistoryScreen(),
      UserListScreen(),
      ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _previousIndex = _currentIndex;
        _currentIndex = index;
      });
      _animationController.forward(from: 0);
    }
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: SizedBox(
          height: 60,
          child: Center(
            child: Icon(
              icon,
              size: isSelected ? 28 : 26,
              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      backgroundColor: Colors.grey.shade50,
      extendBody: true,
      bottomNavigationBar: Container(
        margin: EdgeInsets.only(left: 24, right: 24, bottom: 24),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Color(0xFF2A3139),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return LiquidHighlight(
                  currentIndex: _currentIndex,
                  previousIndex: _previousIndex,
                  animation: _animationController,
                  itemCount: 4,
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                4,
                (index) => _buildNavItem(_icons[index], index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
