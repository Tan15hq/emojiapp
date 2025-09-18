import 'package:flutter/material.dart';
import '../models/custom_emoji.dart';
import '../painters/emoji_painter.dart';
import 'emoji_builder_screen.dart';

class EmojiHome extends StatefulWidget {
  const EmojiHome({super.key});

  @override
  State<EmojiHome> createState() => _EmojiHomeState();
}

class _EmojiHomeState extends State<EmojiHome> {
  String selectedEmoji = "Smiley";
  final List<CustomEmoji> customEmojis = [];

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
          Padding(
            padding: const EdgeInsets.all(8.0),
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
                          EmojiBuilderScreen(existing: customEmojis),
                    ),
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
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.purpleAccent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: CustomPaint(
                painter: EmojiPainter(selectedEmoji, customEmojis),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
