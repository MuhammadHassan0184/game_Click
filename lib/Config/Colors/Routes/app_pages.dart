import 'package:gameclick/features_slices/name_app.dart';
import 'package:gameclick/features_slices/Numpuz_Game/numpuz_screen.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/game_2048_screen.dart';
import 'package:gameclick/app_shell/auth_ui/onboarding/splash.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const ZiSplashScreen()),
    GetPage(name: AppRoutes.home, page: () => const NameAppView()),
    GetPage(
      name: AppRoutes.numpuz,
      page: () => NumpuzScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.puzzle2048,
      page: () => Game2048Screen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
