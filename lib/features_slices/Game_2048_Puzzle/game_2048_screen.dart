import 'package:flutter/material.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Controller/game_2048_controller.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Model/game_2048_model.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Widgets/game_2048_board.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Widgets/game_2048_controls.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Widgets/game_2048_stats.dart';
import 'package:get/get.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';

class Game2048Screen extends GetView<Game2048Controller> {
  Game2048Screen({super.key}) {
    if (!Get.isRegistered<Game2048Controller>()) {
      Get.put(Game2048Controller());
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.isMobile ? 12.0 : 30.0;

    return Scaffold(
      backgroundColor: Game2048Colors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final verticalPadding = constraints.maxHeight < 640 ? 2.0 : 6.0;
            final compact = constraints.maxHeight < 700;

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/Purple_bg.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x330A0520),
                          Color(0x120A0520),
                          Color(0x440A0520),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: SizedBox.expand(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildGameHeader(),

                            SizedBox(height: compact ? 5 : 10),

                            Game2048Stats(controller: controller),

                            SizedBox(height: compact ? 5 : 9),

                            _buildGoalBanner(),

                            SizedBox(height: compact ? 5 : 9),

                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, boardConstraints) {
                                  final boardSide =
                                      boardConstraints.maxWidth <
                                          boardConstraints.maxHeight
                                      ? boardConstraints.maxWidth
                                      : boardConstraints.maxHeight;
                                  final boardWidth = boardSide
                                      .clamp(0.0, 470.0)
                                      .toDouble();

                                  return Center(
                                    child: Container(
                                      width: boardWidth,
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFFFFCF78),
                                            Color(0xFFB6532F),
                                            Color(0xFFFFA849),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(29),
                                        border: Border.all(
                                          color: const Color(
                                            0xFFFFE2A3,
                                          ).withValues(alpha: .75),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFFFFA849,
                                            ).withValues(alpha: .24),
                                            blurRadius: 22,
                                            offset: const Offset(0, 9),
                                          ),
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: .32,
                                            ),
                                            blurRadius: 18,
                                            offset: const Offset(0, 12),
                                          ),
                                        ],
                                      ),
                                      child: Game2048Board(
                                        controller: controller,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            SizedBox(height: compact ? 5 : 9),

                            Game2048Controls(controller: controller),

                            SizedBox(height: compact ? 5 : 9),

                            _buildInstructions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Win / game-over overlay.
                Obx(() {
                  if (!controller.hasWon.value && !controller.gameOver.value) {
                    return const SizedBox.shrink();
                  }

                  return Positioned.fill(child: _buildResultOverlay());
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGameHeader() {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            onPressed: Get.back,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF7C27C9).withValues(alpha: .8),
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: .3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 24),
          ),
        ),
        const Spacer(),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 61,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFFFF1A2),
                          Color(0xFFFFC447),
                          Color(0xFFF48624),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        '2048',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 49,
                          height: .98,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2.5,
                          shadows: [
                            Shadow(
                              color: Color(0xFF8F3519),
                              offset: Offset(0, 4),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: -2,
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: 21,
                      color: Color(0xFFFFD75E),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B38D5), Color(0xFF5E1CB5)],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFFFFC7FF).withValues(alpha: .8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .28),
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'NUMBER PUZZLE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        const SizedBox(width: 44),
      ],
    );
  }

  Widget _buildGoalBanner() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star_rounded,
              size: 15,
              color: const Color(0xFFFFD05B).withValues(alpha: .8),
            ),
            const SizedBox(width: 5),
            const Text(
              'Reach the 2048 tile!',
              style: TextStyle(
                color: Color(0xFFFFE28A),
                fontSize: 15,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(color: Color(0xFF542575), blurRadius: 8)],
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              Icons.star_rounded,
              size: 15,
              color: const Color(0xFFFFD05B).withValues(alpha: .8),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Combine matching numbers and challenge yourself.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .88),
            fontSize: 10,
            height: 1.3,
            shadows: [
              Shadow(color: Colors.black.withValues(alpha: .5), blurRadius: 6),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2C1454).withValues(alpha: .82),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE996FF).withValues(alpha: .42),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .24),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_rounded,
            color: Color(0xFFFFD447),
            size: 27,
            shadows: [Shadow(color: Color(0xFFFFC300), blurRadius: 12)],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HOW TO PLAY',
                  style: TextStyle(
                    color: Color(0xFFFFE39A),
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: .7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Swipe in any direction. Match two equal numbers to merge them.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .88),
                    fontSize: 9,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultOverlay() {
    final won = controller.hasWon.value;

    return Container(
      color: Colors.black.withValues(alpha: .72),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C245C), Game2048Colors.surface],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: (won ? Game2048Colors.accent : Game2048Colors.primary)
                  .withValues(alpha: .35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .3),
                blurRadius: 35,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: (won ? Game2048Colors.accent : Game2048Colors.primary)
                      .withValues(alpha: .13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  won
                      ? Icons.emoji_events_rounded
                      : Icons.sentiment_dissatisfied_rounded,
                  size: 43,
                  color: won ? Game2048Colors.accent : Game2048Colors.primary,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                won ? 'Amazing Work!' : 'Game Over!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 9),

              Text(
                won
                    ? 'You reached the 2048 tile. Keep playing or begin a fresh challenge.'
                    : 'No moves left this round. Start again and beat your best score.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Game2048Colors.muted,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Game2048Colors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    controller.newGame();
                  },
                  child: const Text(
                    'NEW GAME',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),

              if (won) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: controller.continueAfterWin,
                  child: const Text(
                    'KEEP PLAYING',
                    style: TextStyle(
                      color: Game2048Colors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
