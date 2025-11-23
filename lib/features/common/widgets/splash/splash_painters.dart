import 'package:flutter/material.dart';
import 'dart:math' as math;

// Custom painter for dotted curved line connecting avatars
class DottedCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final curvePaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final verticalLinePaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..style = PaintingStyle.fill;

    // Calculate avatar positions (updated to match new positions)
    final avatarPositions = [
      {'x': 55.0, 'y': 105.0},
      {'x': size.width * 0.3, 'y': 90.0},
      {'x': size.width * 0.5, 'y': 80.0},
      {'x': size.width * 0.7, 'y': 90.0},
      {'x': size.width - 55, 'y': 105.0},
    ];

    // Draw the main curved line ABOVE avatars
    final curvePath = Path();

    // Define the curve points that match the wave shape
    final startX = 20.0;
    final endX = size.width - 20;

    // Start from left side
    curvePath.moveTo(startX, 30.0);

    // Create smooth wave curve across the top
    curvePath.cubicTo(
      size.width * 0.15,
      35.0,
      size.width * 0.22,
      20.0,
      size.width * 0.3,
      15.0,
    );

    curvePath.cubicTo(
      size.width * 0.38,
      10.0,
      size.width * 0.42,
      10.0,
      size.width * 0.5,
      10.0,
    );

    curvePath.cubicTo(
      size.width * 0.58,
      10.0,
      size.width * 0.62,
      10.0,
      size.width * 0.7,
      15.0,
    );

    curvePath.cubicTo(
      size.width * 0.78,
      20.0,
      size.width * 0.85,
      35.0,
      endX,
      30.0,
    );

    // Draw the dotted curve
    _drawDottedPath(canvas, curvePath, curvePaint);

    // Calculate exact points on the curve for each avatar
    final curvePoints = [
      {'curveX': 55.0, 'curveY': 30.0},
      {'curveX': size.width * 0.3, 'curveY': 15.0},
      {'curveX': size.width * 0.5, 'curveY': 10.0},
      {'curveX': size.width * 0.7, 'curveY': 15.0},
      {'curveX': size.width - 55, 'curveY': 30.0},
    ];

    // Draw vertical dashed lines connecting curve to avatars
    for (int i = 0; i < avatarPositions.length; i++) {
      final avatarX = avatarPositions[i]['x']!;
      final avatarY = avatarPositions[i]['y']!;
      final curveX = curvePoints[i]['curveX']!;
      final curveYPos = curvePoints[i]['curveY']!;

      _drawDottedVerticalLine(
        canvas,
        Offset(curveX, curveYPos),
        Offset(avatarX, avatarY - 10), // Stop just above avatar
        verticalLinePaint,
      );

      // Draw dot on the curve
      canvas.drawCircle(Offset(curveX, curveYPos), 4, dotPaint);
    }
  }

  void _drawDottedPath(Canvas canvas, Path path, Paint paint) {
    final metric = path.computeMetrics().first;
    const dashLength = 5.0;
    const gapLength = 5.0;
    double distance = 0.0;

    while (distance < metric.length) {
      final start = metric.getTangentForOffset(distance)!.position;
      distance += dashLength;
      if (distance > metric.length) {
        final end = metric.getTangentForOffset(metric.length)!.position;
        canvas.drawLine(start, end, paint);
        break;
      }
      final end = metric.getTangentForOffset(distance)!.position;
      canvas.drawLine(start, end, paint);
      distance += gapLength;
    }
  }

  void _drawDottedVerticalLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    const dashHeight = 5.0;
    const gapHeight = 5.0;

    double currentY = start.dy;

    while (currentY < end.dy) {
      final lineStart = Offset(start.dx, currentY);
      final lineEnd = Offset(
        start.dx,
        (currentY + dashHeight).clamp(start.dy, end.dy),
      );
      canvas.drawLine(lineStart, lineEnd, paint);
      currentY += dashHeight + gapHeight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for top curve connector to main image
class TopCurveConnector extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw dotted vertical line
    const dashHeight = 5.0;
    const dashSpace = 5.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for ripple effect
class RipplePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  RipplePainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (animationValue == 0.0) return;

    // Calculate ripple center (bottom center where button is)
    final center = Offset(size.width / 2, size.height - 100);

    // Maximum radius to cover entire screen
    final maxRadius = math.sqrt(
      math.pow(size.width, 2) + math.pow(size.height, 2),
    );

    // Current radius based on animation value
    final radius = maxRadius * animationValue;

    // Create gradient paint for ripple
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.3 * (1 - animationValue)),
          color.withValues(alpha: 0.1 * (1 - animationValue)),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Draw the ripple circle
    canvas.drawCircle(center, radius, paint);

    // Draw outer ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.4 * (1 - animationValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawCircle(center, radius * 0.8, ringPaint);
  }

  @override
  bool shouldRepaint(RipplePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

