import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Config/Colors/Routes/app_routes.dart';
import 'package:gameclick/features_slices/Home/Model/home_game_model.dart';

class HomeController extends GetxController {
  final RxList<HomeGameModel> games = <HomeGameModel>[
    const HomeGameModel(
      id: '2048',
      title: '2048 Puzzle',
      subtitle: 'Merge the numbers',
      icon: Icons.grid_4x4_rounded,
      startColor: Color(0xFFFFA52F),
      endColor: Color(0xFFDD5B19),
      iconColor: Color(0xFFFFE2A5),
    ),
    const HomeGameModel(
      id: 'tic_tac_toe',
      title: 'Tic Tac Toe',
      subtitle: 'X versus O',
      icon: Icons.grid_on_rounded,
      startColor: Color(0xFF42C987),
      endColor: Color(0xFF167E69),
      iconColor: Color(0xFFB9FFE0),
    ),
    const HomeGameModel(
      id: 'memory_match',
      title: 'Memory Match',
      subtitle: 'Find the pairs',
      icon: Icons.style_rounded,
      startColor: Color(0xFFD66CEB),
      endColor: Color(0xFF803BC9),
      iconColor: Color(0xFFFFD8FF),
    ),
    const HomeGameModel(
      id: 'reaction_test',
      title: 'Reaction Test',
      subtitle: 'Test your speed',
      icon: Icons.bolt_rounded,
      startColor: Color(0xFF329EFF),
      endColor: Color(0xFF3947CB),
      iconColor: Color(0xFFC7E8FF),
    ),
  ].obs;

  void openGame(HomeGameModel game) {
    if (game.id == '2048') {
      Get.toNamed(AppRoutes.puzzle2048);
      return;
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          game.title,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'This game is coming soon. Stay tuned!',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Got it',
              style: TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void openNumpuz() {
    Get.toNamed(AppRoutes.numpuz);
  }

  void openSettings() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Settings',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'App settings will be available here.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}
