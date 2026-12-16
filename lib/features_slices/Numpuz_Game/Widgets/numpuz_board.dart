import 'package:flutter/material.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Controller/numpuz_controller.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_tile.dart';
import 'package:get/get.dart';

class NumpuzBoard extends StatelessWidget {
  final NumpuzController controller;

  const NumpuzBoard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = constraints.maxWidth;
        final outerPadding = boardSize * 0.055;

        return Container(
          width: boardSize,
          height: boardSize,
          padding: EdgeInsets.all(outerPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(boardSize * 0.075),
            border: Border.all(color: const Color(0xFFD6A05D), width: 2),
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
            child: LayoutBuilder(
              builder: (context, innerConstraints) {
                final innerSize = innerConstraints.maxWidth;
                final gap = innerSize * 0.025;
                final tileSize = (innerSize - gap * 2) / 3;

                double positionFor(int index) {
                  return (index % 3) * (tileSize + gap);
                }

                double rowFor(int index) {
                  return (index ~/ 3) * (tileSize + gap);
                }

                return Stack(
                  children: [
                    Positioned.fill(
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF774522),
                              Color(0xFF3E2415),
                              Color(0xFF87512B),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.12),
                      ),
                    ),
                    ...List.generate(9, (index) {
                      return Positioned(
                        left: positionFor(index),
                        top: rowFor(index),
                        width: tileSize,
                        height: tileSize,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF29170D,
                            ).withValues(alpha: 0.52),
                            borderRadius: BorderRadius.circular(
                              tileSize * 0.13,
                            ),
                            border: Border.all(
                              color: const Color(
                                0xFFD59A57,
                              ).withValues(alpha: 0.35),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.24),
                                blurRadius: tileSize * 0.08,
                                offset: Offset(0, tileSize * 0.035),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    Positioned.fill(
                      child: Obx(
                        () => Stack(
                          children: List.generate(9, (index) {
                            final number = controller.tiles[index];

                            if (number == 0) {
                              return const SizedBox.shrink();
                            }

                            return AnimatedPositioned(
                              key: ValueKey(number),
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              left: positionFor(index),
                              top: rowFor(index),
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
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
