import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/game_2048_controller.dart';
import '../Model/game_2048_model.dart';

class Game2048Stats extends StatelessWidget {
  final Game2048Controller controller;

  const Game2048Stats({
    super.key,
    required this.controller,
  });

  Widget _scoreCard({
    required String title,
    required RxInt value,
    required IconData icon,
  }) {
    return Expanded(
      child: Obx(
        () => Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            color: Game2048Colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: .06),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Game2048Colors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Game2048Colors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value.value.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _scoreCard(
          title: 'SCORE',
          value: controller.score,
          icon: Icons.stars_rounded,
        ),
        const SizedBox(width: 12),
        _scoreCard(
          title: 'BEST',
          value: controller.bestScore,
          icon: Icons.emoji_events_rounded,
        ),
      ],
    );
  }
}