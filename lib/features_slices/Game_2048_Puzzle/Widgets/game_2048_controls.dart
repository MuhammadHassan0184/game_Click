import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/game_2048_controller.dart';
import '../Model/game_2048_model.dart';

class Game2048Controls extends StatelessWidget {
  final Game2048Controller controller;

  const Game2048Controls({
    super.key,
    required this.controller,
  });

  Widget _controlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool primary = false,
    bool disabled = false,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: primary
                ? Game2048Colors.primary
                : Game2048Colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: .06),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: disabled
                    ? Game2048Colors.muted.withValues(alpha: .4)
                    : Colors.white,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: disabled
                      ? Game2048Colors.muted.withValues(alpha: .4)
                      : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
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
    return Obx(
      () => Row(
        children: [
          _controlButton(
            icon: Icons.undo_rounded,
            label: 'UNDO',
            onTap: controller.undoMove,
            disabled: !controller.canUndo.value,
          ),
          const SizedBox(width: 10),
          _controlButton(
            icon: Icons.refresh_rounded,
            label: 'RESTART',
            onTap: () => _confirmRestart(context),
          ),
          const SizedBox(width: 10),
          _controlButton(
            icon: Icons.add_rounded,
            label: 'NEW GAME',
            onTap: () => _confirmNewGame(context),
            primary: true,
          ),
        ],
      ),
    );
  }

  void _confirmRestart(BuildContext context) {
    _showConfirmation(
      context,
      title: 'Restart Game?',
      message: 'Your current game progress will be lost.',
    );
  }

  void _confirmNewGame(BuildContext context) {
    _showConfirmation(
      context,
      title: 'Start New Game?',
      message: 'Are you ready for a fresh challenge?',
    );
  }

  void _showConfirmation(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Game2048Colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: Game2048Colors.muted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'CANCEL',
              style: TextStyle(color: Game2048Colors.muted),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.newGame();
            },
            child: const Text(
              'CONTINUE',
              style: TextStyle(
                color: Game2048Colors.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}