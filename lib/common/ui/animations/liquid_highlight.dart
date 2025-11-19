import 'package:flutter/material.dart';

class LiquidHighlight extends StatelessWidget {
  final int currentIndex;
  final int previousIndex;
  final Animation<double> animation;
  final int itemCount;

  const LiquidHighlight({
    super.key,
    required this.currentIndex,
    required this.previousIndex,
    required this.animation,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final navBarWidth = screenWidth - 48 - 16;
    final itemWidth = navBarWidth / itemCount;

    final startPos = previousIndex * itemWidth + itemWidth / 2;
    final endPos = currentIndex * itemWidth + itemWidth / 2;
    final distance = (endPos - startPos).abs();

    final stretchPhase = Interval(0.0, 0.4, curve: Curves.easeInOutCubic);
    final shrinkPhase = Interval(0.6, 1.0, curve: Curves.easeOutCubic);

    final stretchWidth = distance + 56.0;
    final currentWidth = animation.value < 0.4
        ? Tween<double>(begin: 56.0, end: stretchWidth)
            .transform(stretchPhase.transform(animation.value))
        : animation.value < 0.7
            ? stretchWidth
            : Tween<double>(begin: stretchWidth, end: 56.0)
                .transform(shrinkPhase.transform(animation.value));

    final position = Tween<double>(
      begin: startPos,
      end: endPos,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubic,
    ));

    return Positioned(
      left: position.value - currentWidth / 2,
      top: 2,
      child: Container(
        width: currentWidth,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF9C27B0).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}
