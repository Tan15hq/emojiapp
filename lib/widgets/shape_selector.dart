import 'package:flutter/material.dart';

class ShapeSelector extends StatelessWidget {
  final List<String> shapes;
  final String selectedShape;
  final Function(String) onSelected;

  const ShapeSelector({
    super.key,
    required this.shapes,
    required this.selectedShape,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: shapes.map((shape) {
          final isSelected = shape == selectedShape;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? Colors.blueAccent : Colors.grey.shade300,
              ),
              onPressed: () => onSelected(shape),
              child: Text(
                shape,
                style: TextStyle(color: isSelected ? Colors.white : Colors.black),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
