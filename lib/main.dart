// import 'package:flutter/material.dart';
// import 'package:zi_core/zi_core_io.dart';

// import 'app_shell/app_shell_io.dart';

// void main() {
//   ziCoreInit(beta: true);
//   ZiColors.override(
//     ZiColorOverrides(
//       primary: const Color(0xFFF97316),
//       // secondary: const Color(0xFF55FFFF),
//       // tertiary: const Color(0xFF55FF55),
//     ),
//   );
//   AppConfig.environment = ZiEnvironment.production;
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'ZiToKit zi_6',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: ZiColors.primary),
//       ),
//       // home: const MyHomePage(title: 'Flutter Demo Home Page'),
//       home: ZiSplashScreen(),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:gameclick/Config/Colors/Routes/app_pages.dart';
import 'package:gameclick/Config/Colors/Routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:zi_core/zi_core_io.dart';
import 'Config/Colors/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  ziCoreInit(beta: true);

  ZiColors.override(ZiColorOverrides(primary: AppColors.primary));

  runApp(const GameBoxApp());
}

class GameBoxApp extends StatelessWidget {
  const GameBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GameBox',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
        fontFamily: 'Poppins',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
        ),
      ),
    );
  }
}
