import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class RouletteBorderPainter extends CustomPainter {
  const RouletteBorderPainter({
    required this.width,
    required this.color,
    this.dotCount = 0,
    this.dotRadius = 0,
    this.dotColor = const Color(0xFFFFFFFF),
  });

  final double width;
  final Color color;

  /// Number of dots on the ring. 0 draws no dots.
  final int dotCount;
  final double dotRadius;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - width / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );

    if (dotCount <= 0 || dotRadius <= 0) return;

    final dotPaint = Paint()..color = dotColor;
    final effectiveDotRadius = math.min(dotRadius, width / 2);
    final step = 2 * math.pi / dotCount;
    for (var i = 0; i < dotCount; i++) {
      final angle = i * step - math.pi / 2;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        effectiveDotRadius,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(RouletteBorderPainter oldDelegate) =>
      width != oldDelegate.width ||
      color != oldDelegate.color ||
      dotCount != oldDelegate.dotCount ||
      dotRadius != oldDelegate.dotRadius ||
      dotColor != oldDelegate.dotColor;
}
