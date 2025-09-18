import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const EmojiBuilderApp());
}

class EmojiBuilderApp extends StatelessWidget {
  const EmojiBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Emoji Builder",
      debugShowCheckedModeBanner: false,
      home: const EmojiHome(),
    );
  }
}
