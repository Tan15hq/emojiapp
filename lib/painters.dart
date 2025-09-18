import 'package:flutter/material.dart';
import 'models.dart';
import 'dart:math';

class ShapePainter extends CustomPainter {
  final List<PlacedShape> shapes;
  ShapePainter(this.shapes);
  void _drawShape(Canvas canvas, PlacedShape s) {
    final paint = Paint()..color = s.color;
    canvas.save();
    canvas.translate(s.position.dx, s.position.dy);
    canvas.rotate(s.rotation);

    switch (s.type) {
      case "Circle":
        canvas.drawCircle(Offset.zero, s.size / 2, paint);
        break;
      case "Square":
        canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: s.size, height: s.size),
            paint);
        break;
      case "Triangle":
        final path = Path()
          ..moveTo(0, -s.size / 2)
          ..lineTo(-s.size / 2, s.size / 2)
          ..lineTo(s.size / 2, s.size / 2)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case "Arc":
        final rect = Rect.fromCenter(center: Offset.zero, width: s.size, height: s.size);
        final path = Path()..arcTo(rect, pi / 6, 2 * pi / 3, false);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6;
        canvas.drawPath(path, paint);
        break;
    }

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (var s in shapes) {
      final paint = Paint()..color = s.color;
      switch (s.type) {
        case "Circle":
          canvas.drawCircle(s.position, 25, paint);
          break;
        case "Square":
          canvas.drawRect(
              Rect.fromCenter(center: s.position, width: 50, height: 50),
              paint);
          break;
        case "Triangle":
          final path = Path()
            ..moveTo(s.position.dx, s.position.dy - 30)
            ..lineTo(s.position.dx - 30, s.position.dy + 30)
            ..lineTo(s.position.dx + 30, s.position.dy + 30)
            ..close();
          canvas.drawPath(path, paint);
          break;
        case "Arc":
          final rect =
              Rect.fromCenter(center: s.position, width: 60, height: 60);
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

class CombinedPainter extends CustomPainter {
  final List<PlacedShape> shapes;
  final List<List<Offset>> freehandPaths;

  CombinedPainter(this.shapes, this.freehandPaths);

  @override
  void paint(Canvas canvas, Size size) {
    ShapePainter(shapes).paint(canvas, size);

    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (var path in freehandPaths) {
      final p = Path();
      if (path.isNotEmpty) {
        p.moveTo(path.first.dx, path.first.dy);
        for (var point in path.skip(1)) {
          p.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(p, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EmojiPainter extends CustomPainter {
  final String emoji;
  final List<CustomEmoji> savedEmojis;

  EmojiPainter(this.emoji, this.savedEmojis);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    switch (emoji) {
      case "Smiley":
        _drawSmiley(canvas, center, 60);
        break;
      case "Party":
        _drawPartyFace(canvas, center, 70);
        break;
      case "Heart":
        _drawHeart(canvas, center, 100);
        break;
      default:
        final found = savedEmojis.firstWhere(
            (e) => e.name == emoji,
            orElse: () => CustomEmoji("", []));
        for (var shape in found.shapes) {
          ShapePainter([shape]).paint(canvas, size);
        }
        break;
    }
  }

  void _drawSmiley(Canvas canvas, Offset center, double radius) {
    final paint = Paint()..color = Colors.yellow;
    canvas.drawCircle(center, radius, paint);
    paint.color = Colors.black;
    canvas.drawCircle(Offset(center.dx - radius / 2, center.dy - radius / 3), 8, paint);
    canvas.drawCircle(Offset(center.dx + radius / 2, center.dy - radius / 3), 8, paint);
    final rect = Rect.fromCircle(center: center, radius: radius / 1.5);
    final smile = Path()..arcTo(rect, 0.1 * pi, 0.8 * pi, false);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(smile, paint);
  }

  void _drawPartyFace(Canvas canvas, Offset center, double radius) {
    final facePaint = Paint()..color = Colors.yellow;
    canvas.drawCircle(center, radius, facePaint);
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(center.dx - radius / 3, center.dy - radius / 3), 6, eyePaint);
    canvas.drawCircle(Offset(center.dx + radius / 3, center.dy - radius / 3), 6, eyePaint);

    // Smile
    final rect = Rect.fromCircle(center: center, radius: radius / 1.5);
    final smile = Path()..arcTo(rect, 0.1 * pi, 0.8 * pi, false);
    eyePaint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(smile, eyePaint);

    // Party hat
    final hat = Path()
      ..moveTo(center.dx, center.dy - radius * 1.5)
      ..lineTo(center.dx - radius / 1.2, center.dy - radius / 2)
      ..lineTo(center.dx + radius / 1.2, center.dy - radius / 2)
      ..close();
    final hatPaint = Paint()..color = Colors.purple;
    canvas.drawPath(hat, hatPaint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    final double scale = size / 100.0;
    Offset p(double x, double y) =>
        Offset(center.dx + (x - 50) * scale, center.dy + (y - 50) * scale);

    final path = Path();
    path.moveTo(p(10, 30).dx, p(10, 30).dy);
    path.arcToPoint(p(50, 30), radius: Radius.circular(20 * scale), clockwise: true);
    path.arcToPoint(p(90, 30), radius: Radius.circular(20 * scale), clockwise: true);
    path.quadraticBezierTo(p(90, 60).dx, p(90, 60).dy, p(50, 100).dx, p(50, 100).dy);
    path.quadraticBezierTo(p(10, 60).dx, p(10, 60).dy, p(10, 30).dx, p(10, 30).dy);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
// Existing EmojiPainter (Smiley, Party, Heart) can be added here as well.
