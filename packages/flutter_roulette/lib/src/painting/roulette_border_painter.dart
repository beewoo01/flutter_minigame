import 'package:flutter/widgets.dart';

class RouletteBorderPainter extends CustomPainter {
  const RouletteBorderPainter({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2 - width / 2;
    canvas.drawCircle(
      size.center(Offset.zero),
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(RouletteBorderPainter oldDelegate) =>
      width != oldDelegate.width || color != oldDelegate.color;
}
