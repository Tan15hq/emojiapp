import 'package:flutter/material.dart';
import 'dart:math';

class PlacedShape {
  final String type;
  final Offset position;
  final Color color;
  final double size;      // resizing
  final double rotation;  // rotation

  PlacedShape(
    this.type,
    this.position,
    this.color, {
    this.size = 50,
    this.rotation = 0,
  });

  PlacedShape copyWith({Offset? position, double? size, double? rotation}) {
    return PlacedShape(
      type,
      position ?? this.position,
      color,
      size: size ?? this.size,
      rotation: rotation ?? this.rotation,
    );
  }
}

class CustomEmoji {
  final String name;
  final List<PlacedShape> shapes;
  final List<List<Offset>> freehand; 
  final List<Color> freehandColors; // now properly stored

  CustomEmoji(
    this.name,
    this.shapes, {
    this.freehand = const [],
    this.freehandColors = const [],
  });

  CustomEmoji copyWith({
    String? name,
    List<PlacedShape>? shapes,
    List<List<Offset>>? freehand,
  }) {
    return CustomEmoji(
      name ?? this.name,
      shapes ?? this.shapes,
      freehand: freehand ?? this.freehand,
    );
  }
}

enum DrawMode { Shape, Freehand }

class CombinedPainterWithFreehand extends CustomPainter {
  final List<PlacedShape> shapes;
  final List<List<Offset>> freehandPaths;

  CombinedPainterWithFreehand(this.shapes, this.freehandPaths);

  @override
  void paint(Canvas canvas, Size size) {
    // --- Draw Shapes ---
    for (var shape in shapes) {
      final paint = Paint()..color = shape.color;
      canvas.save();
      canvas.translate(shape.position.dx, shape.position.dy);
      canvas.rotate(shape.rotation);

      switch (shape.type) {
        case "Circle":
          canvas.drawCircle(Offset.zero, shape.size / 2, paint);
          break;
        case "Square":
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: shape.size,
              height: shape.size,
            ),
            paint,
          );
          break;
        case "Triangle":
          final path = Path()
            ..moveTo(0, -shape.size / 2)
            ..lineTo(-shape.size / 2, shape.size / 2)
            ..lineTo(shape.size / 2, shape.size / 2)
            ..close();
          canvas.drawPath(path, paint);
          break;
        case "Arc":
          final rect = Rect.fromCenter(
            center: Offset.zero,
            width: shape.size,
            height: shape.size,
          );
          final path = Path()..arcTo(rect, pi / 6, 2 * pi / 3, false);
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4;
          canvas.drawPath(path, paint);
          break;
      }

      canvas.restore();
    }

    // --- Draw Freehand ---
    final freehandPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var pathPoints in freehandPaths) {
      if (pathPoints.length < 2) continue;
      final path = Path()..moveTo(pathPoints[0].dx, pathPoints[0].dy);
      for (int i = 1; i < pathPoints.length; i++) {
        path.lineTo(pathPoints[i].dx, pathPoints[i].dy);
      }
      canvas.drawPath(path, freehandPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
