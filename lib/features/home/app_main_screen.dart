import 'package:chatapp_flutter/common/ui/animations/bubble_highlight.dart';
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
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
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
    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _screens = [
      ChatListScreen(),
      CallHistoryScreen(),
      ChatListScreen(), // Center button screen (placeholder)
      UserListScreen(),
      ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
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
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Icon(
                icon,
                size: isSelected ? 28 : 26,
                color: isSelected
                    ? Color(0xFF9C27B0)
                    : Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterFAB() {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {});
      },
      onTapUp: (_) {
        _onItemTapped(2);
        _fabAnimationController.forward(from: 0);
      },
      onTapCancel: () {
        setState(() {});
      },
      child: AnimatedScale(
        scale: 1.0,
        duration: Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFF9C27B0).withValues(alpha: 0.5),
                blurRadius: 16,
                spreadRadius: 1,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.add,
            color: Colors.white,
            size: 30,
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
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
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
              clipBehavior: Clip.none,
              children: [
                BubbleHighlight(
                  currentIndex: _currentIndex,
                  itemCount: 4,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(_icons[0], 0),
                    _buildNavItem(_icons[1], 1),
                    Expanded(child: SizedBox(height: 60)),
                    _buildNavItem(_icons[2], 3),
                    _buildNavItem(_icons[3], 4),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 30 + 60 + 12 - 30,
            child: _buildCenterFAB(),
          ),
        ],
      ),
    );
  }
}
