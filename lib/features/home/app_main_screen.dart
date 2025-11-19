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
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  final List<Widget> _screens = [
    ChatListScreen(),
    CallHistoryScreen(),
    UserListScreen(),
    ProfileScreen(),
  ];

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
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      _animationController.reset();
      _animationController.forward();
    }
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: Container(
          height: 60,
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: isSelected ? 56 : 50,
            height: isSelected ? 56 : 50,
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              shape: BoxShape.circle,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Color(0xFF9C27B0).withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: ScaleTransition(
              scale: isSelected ? _scaleAnimation : AlwaysStoppedAnimation(1.0),
              child: Icon(
                icon,
                size: isSelected ? 28 : 26,
                color: isSelected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.5),
              ),
            ),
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
      extendBody: true,
      bottomNavigationBar: Container(
        margin: EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: 24,
        ),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            4,
            (index) => _buildNavItem(_icons[index], index),
          ),
        ),
      ),
    );
  }
}
