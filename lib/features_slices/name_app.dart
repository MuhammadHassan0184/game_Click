import 'package:flutter/material.dart';
import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/features_slices/Home/home_screen.dart';
import 'package:zi_core/zi_core_io.dart';

import '../app_shell/app_shell_io.dart';

class NameAppView extends StatefulWidget {
  const NameAppView({super.key});

  @override
  State<NameAppView> createState() => _NameAppViewState();
}

class _NameAppViewState extends State<NameAppView> {
  int pageIndex = 0;

  late final List<Widget> mainPagesView = [HomeScreen(), const MenuView()];

  final List<TabItem> mainPages = [
    TabItem(icon: Icons.home_rounded, title: 'Home'),
    TabItem(icon: Icons.menu_rounded, title: 'Menu'),
  ];

  @override
  Widget build(BuildContext context) {
    return ZiScaffoldB(
      showPagePadding: false,
      body: IndexedStack(index: pageIndex, children: mainPagesView),
      bottomNavigationBar: ZiBottomBar(
        items: mainPages,
        currentIndex: pageIndex,
        onTap: (index) {
          setState(() {
            pageIndex = index;
          });
        },
        type: ZiBottomBarType.fancy,
        style: ZiBottomBarStyle(
          backgroundColor: AppColors.surface,
          color: AppColors.textMuted,
          colorSelected: AppColors.primaryLight,
        ),
      ),
    );
  }
}
