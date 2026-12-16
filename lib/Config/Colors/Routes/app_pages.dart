import 'package:gameclick/features_slices/name_app.dart';
import 'package:gameclick/features_slices/Numpuz_Game/numpuz_screen.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(name: AppRoutes.home, page: () => const NameAppView()),
    GetPage(
      name: AppRoutes.numpuz,
      page: () => NumpuzScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
