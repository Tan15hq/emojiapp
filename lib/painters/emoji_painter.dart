import 'package:flutter/material.dart';
import '../models/custom_emoji.dart';
import '../models/placed_shape.dart';
import 'shape_painter.dart';
import 'dart:math';

class EmojiPainter extends CustomPainter {
  final String emoji;
  final List<CustomEmoji> savedEmojis;
  EmojiPainter(this.emoji, this.savedEmojis);

  @override
  void paint(Canvas canvas, Size size) {
    if (emoji == "Smiley") {
      _drawSmiley(canvas, size.center(Offset.zero), 60);
    } else if (emoji == "Party") {
      _drawPartyFace(canvas, size.center(Offset.zero), 70);
    } else if (emoji == "Heart") {
      _drawHeart(canvas, size.center(Offset.zero), 100);
    } else {
      final found =
          savedEmojis.firstWhere((e) => e.name == emoji, orElse: () => CustomEmoji("", []));
      for (var shape in found.shapes) {
        _drawShape(canvas, shape);
      }
    }
  }

  void _drawShape(Canvas canvas, PlacedShape s) {
    final paint = Paint()..color = s.color;
    switch (s.type) {
      case "Circle":
        canvas.drawCircle(s.position, 25, paint);
        break;
      case "Square":
        canvas.drawRect(
            Rect.fromCenter(center: s.position, width: 50, height: 50), paint);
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
        final rect = Rect.fromCenter(center: s.position, width: 60, height: 60);
        final path = Path()..arcTo(rect, pi / 6, 2 * pi / 3, false);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6;
        canvas.drawPath(path, paint);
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
    final rect = Rect.fromCircle(center: center, radius: radius / 1.5);
    final smile = Path()..arcTo(rect, 0.1 * pi, 0.8 * pi, false);
    eyePaint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(smile, eyePaint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final double scale = size / 100.0;
    Offset p(double x, double y) =>
        Offset(center.dx + (x - 50) * scale, center.dy + (y - 50) * scale);

    final path = Path();
    final Offset p10_30 = p(10, 30);
    path.moveTo(p10_30.dx, p10_30.dy);

    path.arcToPoint(p(50, 30), radius: Radius.circular(20 * scale), clockwise: true);
    path.arcToPoint(p(90, 30), radius: Radius.circular(20 * scale), clockwise: true);
    path.quadraticBezierTo(p(90, 60).dx, p(90, 60).dy, p(50, 100).dx, p(50, 100).dy);
    path.quadraticBezierTo(p(10, 60).dx, p(10, 60).dy, p10_30.dx, p10_30.dy);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
