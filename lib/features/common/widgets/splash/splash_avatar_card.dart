import 'package:flutter/material.dart';
import 'dart:math' as math;

class SplashAvatarCard extends StatelessWidget {
  final int index;
  final double? left;
  final double? right;
  final double top;
  final String imageUrl;
  final double rotationAngle;
  final Color borderColor;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;

  const SplashAvatarCard({
    super.key,
    required this.index,
    this.left,
    this.right,
    required this.top,
    required this.imageUrl,
    required this.rotationAngle,
    required this.borderColor,
    required this.fadeAnimation,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: Transform.rotate(
            angle: rotationAngle * math.pi / 180,
            child: Container(
              width: 70,
              height: 85,
              decoration: BoxDecoration(
                color: borderColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

