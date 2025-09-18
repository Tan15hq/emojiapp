import 'package:flutter/material.dart';
import '../models/placed_shape.dart';
import 'dart:math';

class ShapePainter extends CustomPainter {
  final List<PlacedShape> shapes;
  ShapePainter(this.shapes);

  @override
  void paint(Canvas canvas, Size size) {
    for (var shape in shapes) {
      final paint = Paint()..color = shape.color;
      switch (shape.type) {
        case "Circle":
          canvas.drawCircle(shape.position, 25, paint);
          break;
        case "Square":
          canvas.drawRect(
              Rect.fromCenter(center: shape.position, width: 50, height: 50),
              paint);
          break;
        case "Triangle":
          final path = Path()
            ..moveTo(shape.position.dx, shape.position.dy - 30)
            ..lineTo(shape.position.dx - 30, shape.position.dy + 30)
            ..lineTo(shape.position.dx + 30, shape.position.dy + 30)
            ..close();
          canvas.drawPath(path, paint);
          break;
        case "Arc":
          final rect =
              Rect.fromCenter(center: shape.position, width: 60, height: 60);
          final path = Path()..arcTo(rect, pi / 6, 2 * pi / 3, false);
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6;
          canvas.drawPath(path, paint);
          break;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
