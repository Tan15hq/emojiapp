import 'package:flutter/material.dart';
import 'models.dart';
import 'builder_screen.dart';
import 'painters.dart';
import 'dart:math';

//import 'package:inclass04/painters.dart';

class EmojiHome extends StatefulWidget {
  const EmojiHome({super.key});
  @override
  State<EmojiHome> createState() => _EmojiHomeState();
}

class _EmojiHomeState extends State<EmojiHome> {
  String selectedEmoji = "Smiley";
  final List<CustomEmoji> customEmojis = [];
  final List<PlacedShape> freehandShapes = []; // new for freehand
  bool freehandMode = false; // toggle freehand drawing
  int colorIndex = 0;
  final List<Color> palette = [
    Colors.yellow,
    Colors.orange,
    Colors.pink,
    Colors.cyan,
    Colors.green,
    Colors.purple,
  ];

  @override
  Widget build(BuildContext context) {
    final allEmojiNames = [
      "Smiley",
      "Party",
      "Heart",
      ...customEmojis.map((e) => e.name),
      "➕ Create New Emoji"
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Emoji Drawer")),
      body: Column(
        children: [
          // Dropdown
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: selectedEmoji,
                    isExpanded: true,
                    items: allEmojiNames
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) async {
                      if (val == "➕ Create New Emoji") {
                        final newEmoji = await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EmojiBuilderScreen(existing: customEmojis)),
                        );
                        if (newEmoji != null) {
                          setState(() {
                            customEmojis.add(newEmoji);
                            selectedEmoji = newEmoji.name;
                          });
                        }
                      } else {
                        setState(() => selectedEmoji = val!);
                      }
                    },
                  ),
                ),
                // Toggle freehand button
                IconButton(
                  icon: Icon(
                    freehandMode ? Icons.brush : Icons.brush_outlined,
                    color: freehandMode ? Colors.blue : Colors.grey,
                  ),
                  onPressed: () => setState(() => freehandMode = !freehandMode),
                ),
              ],
            ),
          ),

          // Canvas
          Expanded(
            child: GestureDetector(
              onPanUpdate: (details) {
                if (!freehandMode) return;
                if (palette.isEmpty) return;

                final color = palette[colorIndex % palette.length];
                setState(() {
                  freehandShapes.add(
                    PlacedShape("Freehand", details.localPosition, color),
                  );
                  colorIndex++;
                });
              },
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFEFE3F0), Color(0xFFE4CCE9)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: CustomPaint(
                  painter: EmojiPainterWithFreehand(
                      selectedEmoji, customEmojis, freehandShapes),
                ),
              ),
            ),
          ),

          // Clear freehand button
          if (freehandMode)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () => setState(() => freehandShapes.clear()),
                icon: const Icon(Icons.delete),
                label: const Text("Clear Drawing"),
              ),
            ),
        ],
      ),
    );
  }
}

/// Painter including freehand
class EmojiPainterWithFreehand extends CustomPainter {
  final String emoji;
  final List<CustomEmoji> savedEmojis;
  final List<PlacedShape> freehandShapes;

  EmojiPainterWithFreehand(this.emoji, this.savedEmojis, this.freehandShapes);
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

    // Hat
    final hat = Path()
      ..moveTo(center.dx, center.dy - radius * 1.5)
      ..lineTo(center.dx - radius / 1.2, center.dy - radius / 2)
      ..lineTo(center.dx + radius / 1.2, center.dy - radius / 2)
      ..close();
    final hatPaint = Paint()..color = Colors.purple;
    canvas.drawPath(hat, hatPaint);

    // Confetti
    final confettiPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      confettiPaint.color = Colors.primaries[i % Colors.primaries.length];
      canvas.drawCircle(
        Offset(center.dx + (radius * 1.5 * cos(i.toDouble())),
            center.dy + (radius * 1.5 * sin(i.toDouble()))),
        4,
        confettiPaint,
      );
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size) {
    final paint = Paint()..color = Colors.red..style = PaintingStyle.fill;
    final double scale = size / 100.0;
    Offset p(double x, double y) => Offset(center.dx + (x - 50) * scale, center.dy + (y - 50) * scale);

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

  void _drawShape(Canvas canvas, PlacedShape s) {
    final paint = Paint()..color = s.color;
    switch (s.type) {
      case "Circle":
        canvas.drawCircle(s.position, 25, paint);
        break;
      case "Square":
        canvas.drawRect(Rect.fromCenter(center: s.position, width: 50, height: 50), paint);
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

  @override
  void paint(Canvas canvas, Size size) {
    // Draw predefined emoji
    if (emoji == "Smiley") {
      _drawSmiley(canvas, size.center(Offset.zero), 60);
    } else if (emoji == "Party") {
      _drawPartyFace(canvas, size.center(Offset.zero), 70);
    } else if (emoji == "Heart") {
      _drawHeart(canvas, size.center(Offset.zero), 100);
    } else {
      final found = savedEmojis.firstWhere(
          (e) => e.name == emoji,
          orElse: () => CustomEmoji("", []));
      if (found.shapes.isNotEmpty) {
        for (var shape in found.shapes) {
          _drawShape(canvas, shape);
        }
      }
    }
    
    // Draw freehand shapes safely
    for (var s in freehandShapes) {
      final paint = Paint()..color = s.color..strokeWidth = 4..style = PaintingStyle.stroke;
      canvas.drawCircle(s.position, 2, paint); // small circle for freehand
    }
  }
  
  // Existing helper methods (_drawSmiley, _drawPartyFace, _drawHeart, _drawShape)
  // ...copy from your previous EmojiPainter class
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}