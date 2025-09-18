import 'package:flutter/material.dart';
import 'models.dart';
import 'painters.dart';
import 'dart:math';

enum DrawMode { Shape, Freehand }

class EmojiBuilderScreen extends StatefulWidget {
  final List<CustomEmoji> existing;
  const EmojiBuilderScreen({super.key, required this.existing});

  @override
  State<EmojiBuilderScreen> createState() => _EmojiBuilderScreenState();
}

class _EmojiBuilderScreenState extends State<EmojiBuilderScreen> {
  String selectedShape = "Circle";
  DrawMode drawMode = DrawMode.Shape;

  final List<PlacedShape> placedShapes = [];
  final List<List<Offset>> freehandPaths = [];

  final List<Color> palette = [
    Colors.yellow,
    Colors.orange,
    Colors.pink,
    Colors.cyan,
    Colors.green,
    Colors.purple,
  ];
  int colorIndex = 0;

  PlacedShape? selectedShapeForMove;
  Offset? shapeStartPosition;
  double shapeStartSize = 50;
  double shapeStartRotation = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create New Emoji"),
        backgroundColor: const Color(0xFFDACDF0),
      ),
      body: Column(
        children: [
          // Shape & Mode Selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...["Circle", "Square", "Triangle", "Arc"].map((shape) {
                  return Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: selectedShape == shape
                              ? Colors.blueAccent
                              : Colors.grey.shade300),
                      onPressed: () {
                        setState(() {
                          selectedShape = shape;
                          drawMode = DrawMode.Shape;
                        });
                      },
                      child: Text(shape,
                          style: TextStyle(
                              color: selectedShape == shape
                                  ? Colors.white
                                  : Colors.black)),
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: drawMode == DrawMode.Freehand
                            ? Colors.blueAccent
                            : Colors.grey.shade300),
                    onPressed: () => setState(() => drawMode = DrawMode.Freehand),
                    child: Text("Freehand",
                        style: TextStyle(
                            color: drawMode == DrawMode.Freehand
                                ? Colors.white
                                : Colors.black)),
                  ),
                )
              ],
            ),
          ),
          // Canvas
          Expanded(
            child: GestureDetector(
              onTapDown: (details) {
                if (drawMode == DrawMode.Shape) {
                  setState(() {
                    placedShapes.add(PlacedShape(
                      selectedShape,
                      details.localPosition,
                      palette[colorIndex % palette.length],
                      size: 50,
                      rotation: 0,
                    ));
                    colorIndex++;
                  });
                }
              },
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: GestureDetector(
                  onScaleStart: (details) {
                    if (drawMode == DrawMode.Freehand) {
                      freehandPaths.add([details.localFocalPoint]);
                    } else {
                      for (var shape in placedShapes.reversed) {
                        final dx =
                            (details.localFocalPoint.dx - shape.position.dx).abs();
                        final dy =
                            (details.localFocalPoint.dy - shape.position.dy).abs();
                        if (dx <= shape.size / 2 && dy <= shape.size / 2) {
                          selectedShapeForMove = shape;
                          shapeStartPosition = shape.position;
                          shapeStartSize = shape.size;
                          shapeStartRotation = shape.rotation;
                          break;
                        }
                      }
                    }
                  },
                  onScaleUpdate: (details) {
                    if (drawMode == DrawMode.Freehand) {
                      setState(() {
                        freehandPaths.last.add(details.localFocalPoint);
                      });
                    } else if (selectedShapeForMove != null &&
                        shapeStartPosition != null) {
                      setState(() {
                        final index = placedShapes.indexOf(selectedShapeForMove!);
                        if (index != -1) {
                          final newPosition =
                              shapeStartPosition! + details.focalPointDelta;
                          shapeStartPosition = newPosition;

                          final newSize = shapeStartSize * details.scale;
                          final newRotation = shapeStartRotation + details.rotation;
                          placedShapes[index] = selectedShapeForMove!.copyWith(
                            position: newPosition,
                            size: newSize,
                            rotation: newRotation,
                          );
                        }
                      });
                    }
                  },
                  onScaleEnd: (_) {
                    selectedShapeForMove = null;
                    shapeStartPosition = null;
                  },
                  child: CustomPaint(
                    painter: CombinedPainterWithFreehand(
                        placedShapes, freehandPaths),
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ),
            ),
          ),
          // Save & Clear
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (placedShapes.isNotEmpty || freehandPaths.isNotEmpty) {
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
                onPressed: () => setState(() {
                  placedShapes.clear();
                  freehandPaths.clear();
                }),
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

extension PlacedShapeCopy on PlacedShape {
  PlacedShape copyWith({
    Offset? position,
    double? size,
    double? rotation,
  }) =>
      PlacedShape(
        type,
        position ?? this.position,
        color,
        size: size ?? this.size,
        rotation: rotation ?? this.rotation,
      );
}
