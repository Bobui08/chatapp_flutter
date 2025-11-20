import 'package:flutter/material.dart';

class BubbleHighlight extends StatelessWidget {
  final int currentIndex;
  final int itemCount;

  const BubbleHighlight({
    super.key,
    required this.currentIndex,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    if (currentIndex == 2) {
      return SizedBox.shrink();
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final totalWidth = screenWidth - 48 - 16;
    
    final adjustedIndex = currentIndex > 2 ? currentIndex - 1 : currentIndex;
    final sectionWidth = totalWidth / 5;
    
    double getLeftPosition() {
      switch (adjustedIndex) {
        case 0:
          return sectionWidth * 0.5 - 4;
        case 1:
          return sectionWidth * 1.5 - 4;
        case 2:
          return sectionWidth * 3.5 - 4;
        case 3:
          return sectionWidth * 4.5 - 4;
        default:
          return 0;
      }
    }

    return AnimatedPositioned(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      left: getLeftPosition(),
      bottom: 4,
      child: AnimatedOpacity(
        duration: Duration(milliseconds: 200),
        opacity: 1.0,
        child: AnimatedScale(
          scale: 1.0,
          duration: Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF9C27B0).withValues(alpha: 0.6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
