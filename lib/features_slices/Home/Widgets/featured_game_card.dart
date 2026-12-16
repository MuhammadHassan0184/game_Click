import 'package:flutter/material.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';

class FeaturedGameCard extends StatelessWidget {
  final VoidCallback onPlayTap;

  const FeaturedGameCard({super.key, required this.onPlayTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 360;
        final bannerHeight = width < 600
            ? (width * 0.56).clamp(205.0, 260.0).toDouble()
            : (width * 0.27).clamp(230.0, 320.0).toDouble();
        final textWidth = compact
            ? 0.66
            : width < 600
            ? 0.62
            : 0.54;
        final sidePadding = (width * 0.045).clamp(12.0, 22.0);

        return Container(
          height: bannerHeight,
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.7),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.17),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/home_Floating_Puzzle_Island.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF4731A0),
                            Color(0xFF171044),
                            Color(0xFF24175F),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.extension_rounded,
                          color: AppColors.primaryLight,
                          size: 85,
                        ),
                      ),
                    );
                  },
                ),

                // Dark overlay keeps the text readable.
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFF160D45).withValues(alpha: 0.94),
                        const Color(0xFF160D45).withValues(alpha: 0.72),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.43, 1.0],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(sidePadding),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: textWidth,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: AppColors.primaryLight.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFFD45C),
                                  size: 15,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'FEATURED GAME',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: context
                                          .scaledFont(9)
                                          .clamp(8.0, 11.0),
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Numpuz',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFFFFC34F),
                              fontSize: context
                                  .scaledFont(30)
                                  .clamp(24.0, 38.0),
                              fontWeight: FontWeight.w900,
                              height: 1,
                              letterSpacing: -1,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 8,
                                  offset: Offset(2, 3),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'CLASSIC',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: context
                                  .scaledFont(21)
                                  .clamp(17.0, 25.0),
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Slide, solve and beat the levels!',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.85),
                              fontSize: context
                                  .scaledFont(11)
                                  .clamp(10.0, 13.0),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Material(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(30),
                            child: InkWell(
                              onTap: onPlayTap,
                              borderRadius: BorderRadius.circular(30),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context
                                      .widthPct(0.035)
                                      .clamp(11.0, 17.0),
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Color(0xFF142A37),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Play Now',
                                      style: TextStyle(
                                        color: const Color(0xFF142A37),
                                        fontSize: context
                                            .scaledFont(12)
                                            .clamp(11.0, 14.0),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
