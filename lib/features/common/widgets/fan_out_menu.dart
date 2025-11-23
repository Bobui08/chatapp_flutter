import 'dart:math' as math;
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

class FanOutMenuController {
  void Function()? _closeCallback;

  void attach(void Function() closeCallback) {
    _closeCallback = closeCallback;
  }

  void close() {
    _closeCallback?.call();
  }

  void detach() {
    _closeCallback = null;
  }
}

class FanOutMenu extends StatefulWidget {
  final VoidCallback onClose;
  final FanOutMenuController? controller;

  const FanOutMenu({super.key, required this.onClose, this.controller});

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
    widget.controller?.attach(_close);
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    _controller.reverse().then((_) => widget.onClose());
  }

  void _handleMenuItemTap(MenuItemData item) {
    _close();
    
    // Navigate based on label
    if (item.label == 'Scan QR') {
      context.push(Routes.scanQR);
    } else if (item.label == 'Share') {
      context.push(Routes.myQR);
    }
    // TODO: Add navigation for other menu items
  }

  Widget _buildArcBackground() {
    final arcAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    return Positioned(
      left: 0,
      right: 0,
      bottom: 50,
      child: AnimatedBuilder(
        animation: arcAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: arcAnimation.value,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 180),
              painter: ArcBackgroundPainter(
                animationValue: arcAnimation.value,
              ),
            ),
          );
        },
      ),
    );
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
                  _buildArcBackground(),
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
              _handleMenuItemTap(item);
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

class ArcBackgroundPainter extends CustomPainter {
  final double animationValue;

  ArcBackgroundPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height;
    
    final radius = 90.0;
    final startAngle = math.pi * 10 / 9;
    final sweepAngle = math.pi * 7 / 9;
    
    final middleAngle = startAngle + sweepAngle / 2;
    final arcCenterX = centerX + (radius * 0.5) * math.cos(middleAngle);
    final arcCenterY = centerY + (radius * 0.5) * math.sin(middleAngle);
    
    final paint = Paint()
      ..color = Color(0xFF7C4DFF).withValues(alpha: 0.18 * animationValue)
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final circleRadius = 98.0;
    
    final arcRect = Rect.fromCircle(
      center: Offset(arcCenterX, arcCenterY),
      radius: circleRadius,
    );
    
    path.addArc(
      arcRect,
      math.pi,
      math.pi,
    );
    
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(ArcBackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
