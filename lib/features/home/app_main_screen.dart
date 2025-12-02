import 'package:chatapp_flutter/features/common/animations/bubble_highlight.dart';
import 'package:chatapp_flutter/features/common/widgets/fan_out_menu.dart';
import 'package:chatapp_flutter/features/chat/ui/chat_list_screen.dart';
import 'package:chatapp_flutter/features/call-history/ui/call_history_screen.dart';
import 'package:chatapp_flutter/features/profile/ui/profile_screen.dart';
import 'package:chatapp_flutter/features/chat/ui/user_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chatapp_flutter/core/themes/app_color.dart';
import 'package:ionicons/ionicons.dart';
import 'package:chatapp_flutter/features/chat/providers/unread_count_provider.dart';

class AppMainScreen extends ConsumerStatefulWidget {
  const AppMainScreen({super.key});

  @override
  ConsumerState<AppMainScreen> createState() => _AppMainScreenState();
}

class _AppMainScreenState extends ConsumerState<AppMainScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isMenuOpen = false;
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late AnimationController _fabRotationController;
  late final List<Widget> _screens;
  final FanOutMenuController _menuController = FanOutMenuController();

  final List<IconData> _icons = [
    Ionicons.chatbubble_ellipses_outline,
    Ionicons.people_outline,
    Ionicons.videocam_outline,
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
    _fabRotationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _screens = [
      ChatListScreen(),
      UserListScreen(),
      const SizedBox(), // Placeholder for FAB
      CallHistoryScreen(),
      ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabAnimationController.dispose();
    _fabRotationController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_isMenuOpen) {
      _menuController.close();
    } else {
      setState(() {
        _isMenuOpen = true;
      });
      _fabRotationController.forward();
    }
  }

  void _closeMenu() {
    setState(() {
      _isMenuOpen = false;
    });
    _fabRotationController.reverse();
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
          height: 50,
          child: Center(
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: index == 0
                  ? Consumer(
                      builder: (context, ref, child) {
                        final unreadCount = ref.watch(unreadCountProvider);
                        return Badge(
                          isLabelVisible: unreadCount > 0,
                          label: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                          ),
                          backgroundColor: Colors.red,
                          child: Icon(
                            icon,
                            size: isSelected ? 28 : 26,
                            color: isSelected
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.5),
                          ),
                        );
                      },
                    )
                  : Icon(
                      icon,
                      size: isSelected ? 28 : 26,
                      color: isSelected
                          ? AppColors.primary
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
      onTap: _toggleMenu,
      child: AnimatedBuilder(
        animation: _fabRotationController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _fabRotationController.value * 0.125 * 2 * 3.14159,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 1,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.add, color: Colors.white, size: 30),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _currentIndex, children: _screens),
          if (_isMenuOpen)
            FanOutMenu(controller: _menuController, onClose: _closeMenu),
        ],
      ),
      backgroundColor: Colors.grey.shade50,
      extendBody: true,
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            margin: EdgeInsets.only(left: 24, right: 24, bottom: 24),
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.navBarBackground,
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
                BubbleHighlight(currentIndex: _currentIndex, itemCount: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(_icons[0], 0),
                    _buildNavItem(_icons[1], 1),
                    Expanded(child: SizedBox(height: 56)),
                    _buildNavItem(_icons[2], 3),
                    _buildNavItem(_icons[3], 4),
                  ],
                ),
              ],
            ),
          ),
          Positioned(bottom: 28 + 56 + 8 - 30, child: _buildCenterFAB()),
        ],
      ),
    );
  }
}
