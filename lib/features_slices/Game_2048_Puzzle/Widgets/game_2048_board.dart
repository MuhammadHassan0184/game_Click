import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math' as math;

import '../Controller/game_2048_controller.dart';
import '../Model/game_2048_model.dart';
import 'game_2048_tile.dart';

class Game2048Board extends StatelessWidget {
  final Game2048Controller controller;

  const Game2048Board({
    super.key,
    required this.controller,
  });

  void _handleSwipe(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;

    if (velocity.distance < 80) return;

    if (velocity.dx.abs() > velocity.dy.abs()) {
      controller.move(
        velocity.dx > 0
            ? MoveDirection.right
            : MoveDirection.left,
      );
    } else {
      controller.move(
        velocity.dy > 0
            ? MoveDirection.down
            : MoveDirection.up,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = math.min(
          constraints.maxWidth,
          460.0,
        );

        const inset = 11.0;
        const gap = 9.0;

        final cellSize =
            (boardSize - (inset * 2) - (gap * 3)) / 4;

        return Center(
          child: SizedBox(
            width: boardSize,
            child: AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanEnd: _handleSwipe,
                child: Container(
                  decoration: BoxDecoration(
                    color: Game2048Colors.board,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .07),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .25),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Empty grid cells.
                      for (int row = 0; row < 4; row++)
                        for (int col = 0; col < 4; col++)
                          Positioned(
                            left: inset + col * (cellSize + gap),
                            top: inset + row * (cellSize + gap),
                            width: cellSize,
                            height: cellSize,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Game2048Colors.emptyCell,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),

                      // Animated number tiles.
                      Obx(
                        () => Stack(
                          children: [
                            for (final tile in controller.tiles)
                              AnimatedPositioned(
                                key: ValueKey(tile.id),
                                duration: const Duration(
                                  milliseconds: 145,
                                ),
                                curve: Curves.easeOutCubic,
                                left: inset +
                                    tile.col * (cellSize + gap),
                                top: inset +
                                    tile.row * (cellSize + gap),
                                width: cellSize,
                                height: cellSize,
                                child: Game2048Tile(
                                  tile: tile,
                                  size: cellSize,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}