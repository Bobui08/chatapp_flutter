import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Custom painter for dashed circle border
/// Used for drawing circular borders with dashed pattern
class DashedCircleBorder extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  DashedCircleBorder({
    required this.color,
    this.strokeWidth = 2.0,
    this.dashWidth = 5.0,
    this.dashSpace = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final circumference = 2 * math.pi * radius;

    // Calculate how many dashes can fit evenly around the circle
    final totalDashSpace = dashWidth + dashSpace;
    final dashCount = (circumference / totalDashSpace).round();

    // Recalculate dash and space to fit evenly
    final adjustedTotalSpace = circumference / dashCount;
    final adjustedDashAngle = (dashWidth / circumference) * 2 * math.pi;
    final adjustedSpaceAngle =
        (adjustedTotalSpace / radius) - adjustedDashAngle;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * (adjustedDashAngle + adjustedSpaceAngle);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        adjustedDashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
