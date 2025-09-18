import 'package:flutter/material.dart';
import '../models/placed_shape.dart';
import '../models/custom_emoji.dart';
import '../widgets/shape_selector.dart';
import '../painters/shape_painter.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class EmojiBuilderScreen extends StatefulWidget {
  final List<CustomEmoji> existing;
  const EmojiBuilderScreen({super.key, required this.existing});

  @override
  State<EmojiBuilderScreen> createState() => _EmojiBuilderScreenState();
}

class _EmojiBuilderScreenState extends State<EmojiBuilderScreen> {
  String selectedShape = "Circle";
  final List<PlacedShape> placedShapes = [];
  final List<Color> palette = [
    Colors.yellow,
    Colors.orange,
    Colors.pink,
    Colors.cyan,
    Colors.green,
    Colors.purple,
  ];
  int colorIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create New Emoji")),
      body: Column(
        children: [
          ShapeSelector(
            shapes: ["Circle", "Square", "Triangle", "Arc"],
            selectedShape: selectedShape,
            onSelected: (val) => setState(() => selectedShape = val),
          ),
          Expanded(
            child: GestureDetector(
              onTapDown: (details) {
                setState(() {
                  placedShapes.add(PlacedShape(
                      selectedShape,
                      details.localPosition,
                      palette[colorIndex % palette.length]));
                  colorIndex++;
                });
              },
              child: CustomPaint(
                painter: ShapePainter(placedShapes),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (placedShapes.isNotEmpty) {
                    final newEmoji = CustomEmoji(
                        "Custom${widget.existing.length + 1}",
                        List.from(placedShapes));
                    Navigator.pop(context, newEmoji);
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text("Save Emoji"),
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() => placedShapes.clear()),
                icon: const Icon(Icons.delete),
                label: const Text("Clear"),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
