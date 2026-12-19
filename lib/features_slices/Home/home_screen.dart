import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';

import 'package:gameclick/features_slices/Home/Controller/home_controller.dart';
import 'package:gameclick/features_slices/Home/Widgets/home_header.dart';
import 'package:gameclick/features_slices/Home/Widgets/featured_game_card.dart';
import 'package:gameclick/features_slices/Home/Widgets/home_section_title.dart';
import 'package:gameclick/features_slices/Home/Widgets/home_game_card.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/Purple_bg.png', fit: BoxFit.cover),
          const Opacity(
            opacity: 0.55,
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableWidth = constraints.maxWidth.clamp(
                    0.0,
                    1280.0,
                  );
                  final horizontalPadding = (availableWidth * 0.045).clamp(
                    14.0,
                    28.0,
                  );
                  final contentWidth = availableWidth - horizontalPadding * 2;
                  final crossAxisCount = contentWidth >= 1120
                      ? 5
                      : contentWidth >= 850
                      ? 4
                      : contentWidth >= 600
                      ? 3
                      : 2;

                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            context.heightPct(0.018),
                            horizontalPadding,
                            context.heightPct(0.025),
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // Header
                              HomeHeader(
                                onSettingsTap: controller.openSettings,
                              ),

                              SizedBox(height: context.heightPct(0.025)),

                              // Featured game
                              FeaturedGameCard(
                                onPlayTap: controller.openNumpuz,
                              ),

                              SizedBox(height: context.heightPct(0.025)),

                              // Section heading
                              const HomeSectionTitle(
                                title: 'All Games',
                                subtitle: 'Choose your next challenge',
                              ),

                              SizedBox(height: context.heightPct(0.01)),
                            ]),
                          ),
                        ),

                        // Game cards
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            0,
                            horizontalPadding,
                            context.heightPct(0.035),
                          ),
                          sliver: Obx(
                            () => SliverGrid(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final game = controller.games[index];

                                return HomeGameCard(
                                  game: game,
                                  onTap: () => controller.openGame(game),
                                );
                              }, childCount: controller.games.length),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: (contentWidth * 0.025)
                                        .clamp(12.0, 24.0),
                                    mainAxisSpacing: 16,
                                    childAspectRatio: crossAxisCount >= 4
                                        ? 1.12
                                        : crossAxisCount == 3
                                        ? 1.05
                                        : 1.08,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
