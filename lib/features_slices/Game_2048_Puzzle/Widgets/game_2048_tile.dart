import 'package:flutter/material.dart';

import '../Model/game_2048_model.dart';

class Game2048Tile extends StatelessWidget {
  final Game2048TileModel tile;
  final double size;

  const Game2048Tile({
    super.key,
    required this.tile,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final color = Game2048Colors.tileColor(tile.value);

    final fontSize = size *
        (tile.value >= 1000
            ? 0.27
            : tile.value >= 100
                ? 0.31
                : 0.37);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * .19),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .22),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 130),
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: child,
          );
        },
        child: FittedBox(
          key: ValueKey(tile.value),
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(
              tile.value.toString(),
              style: TextStyle(
                color: Game2048Colors.tileTextColor(
                  tile.value,
                ),
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}