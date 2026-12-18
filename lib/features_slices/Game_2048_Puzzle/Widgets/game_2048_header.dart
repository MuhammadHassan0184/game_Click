import 'package:flutter/material.dart';
import '../Model/game_2048_model.dart';

class Game2048Header extends StatelessWidget {
  final VoidCallback onBack;

  const Game2048Header({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          style: IconButton.styleFrom(
            backgroundColor: Game2048Colors.surface,
            foregroundColor: Colors.white,
            fixedSize: const Size(46, 46),
          ),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const Spacer(),
        Column(
          children: [
            const Text(
              '2048',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            Text(
              'NUMBER PUZZLE',
              style: TextStyle(
                color: Game2048Colors.muted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const Spacer(),
        const SizedBox(width: 46),
      ],
    );
  }
}