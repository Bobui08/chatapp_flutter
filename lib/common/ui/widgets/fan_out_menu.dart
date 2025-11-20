import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class FanOutMenu extends StatefulWidget {
  final VoidCallback onClose;

  const FanOutMenu({super.key, required this.onClose});

  @override
  State<FanOutMenu> createState() => _FanOutMenuState();
}

class _FanOutMenuState extends State<FanOutMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _overlayAnimation;

  final List<MenuItemData> _menuItems = [
    MenuItemData(
      icon: Ionicons.chatbubble,
      label: 'New Chat',
      color: Color(0xFF9C27B0),
    ),
    MenuItemData(
      icon: Ionicons.people,
      label: 'New Group',
      color: Color(0xFF2196F3),
    ),
    MenuItemData(
      icon: Ionicons.qr_code,
      label: 'Scan QR',
      color: Color(0xFFFF5722),
    ),
    MenuItemData(
      icon: Ionicons.share_social,
      label: 'Share',
      color: Color(0xFF4CAF50),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    _overlayAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    _controller.reverse().then((_) => widget.onClose());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: _close,
          child: AnimatedBuilder(
            animation: _overlayAnimation,
            builder: (context, child) {
              return Container(
                color: Colors.black.withValues(alpha: 0.5 * _overlayAnimation.value),
              );
            },
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: [
                  for (int i = 0; i < _menuItems.length; i++)
                    _buildMenuItem(_menuItems[i], i),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(MenuItemData item, int index) {
    final delay = index * 0.05;
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay,
        0.8 + delay,
        curve: Curves.easeOutBack,
      ),
    );

    final radius = 90.0;
    final startAngle = math.pi * 10 / 9; 
    final sweepAngle = math.pi * 7 / 9; 
    final angle = startAngle + (sweepAngle / (_menuItems.length - 1)) * index;

    final dx = radius * math.cos(angle);
    final dy = -radius * math.sin(angle); 

    return Positioned(
      left: MediaQuery.of(context).size.width / 2 - 22 + dx * animation.value,
      bottom: 58 + 22 + dy * animation.value,
      child: Transform.scale(
        scale: animation.value.clamp(0.0, 1.0),
        child: Opacity(
          opacity: animation.value.clamp(0.0, 1.0),
          child: GestureDetector(
            onTap: () {
              _close();
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    item.color,
                    item.color.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: item.color.withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                item.icon,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MenuItemData {
  final IconData icon;
  final String label;
  final Color color;

  MenuItemData({
    required this.icon,
    required this.label,
    required this.color,
  });
}
