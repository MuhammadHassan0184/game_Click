import 'package:flutter/material.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Controller/numpuz_controller.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_tile.dart';
import 'package:get/get.dart';


class NumpuzBoard extends StatelessWidget {
  final NumpuzController controller;

  const NumpuzBoard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = constraints.maxWidth;

        final outerPadding = boardSize * 0.065;
        final gap = boardSize * 0.018;

        final tileSize =
            (boardSize - (outerPadding * 2) - (gap * 2)) / 3;

        return Container(
          width: boardSize,
          height: boardSize,
          padding: EdgeInsets.all(outerPadding * 0.52),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(boardSize * 0.075),
            border: Border.all(
              color: const Color(0xFFD6A05D),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.42),
                blurRadius: 25,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(boardSize * 0.05),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/Wooden_Sliding_Puzzle_Board.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF774522),
                              Color(0xFF3E2415),
                              Color(0xFF87512B),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                      );
                    },
                  ),
                ),

                // Inner board shading.
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.12),
                    ),
                  ),
                ),

                Obx(
                  () => Stack(
                    children: List.generate(9, (index) {
                      final number = controller.tiles[index];

                      if (number == 0) {
                        return const SizedBox.shrink();
                      }

                      final row = index ~/ 3;
                      final column = index % 3;

                      final left = outerPadding * 0.48 +
                          column * (tileSize + gap);

                      final top = outerPadding * 0.48 +
                          row * (tileSize + gap);

                      return AnimatedPositioned(
                        key: ValueKey(number),
                        duration: const Duration(milliseconds: 190),
                        curve: Curves.easeOutCubic,
                        left: left,
                        top: top,
                        width: tileSize,
                        height: tileSize,
                        child: NumpuzTile(
                          number: number,
                          size: tileSize,
                          isHighlighted:
                              controller.highlightedTile.value == index,
                          onTap: () => controller.moveTile(index),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}