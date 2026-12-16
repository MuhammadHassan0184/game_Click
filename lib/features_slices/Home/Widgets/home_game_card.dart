import 'package:flutter/material.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';
import 'package:gameclick/features_slices/Home/Model/home_game_model.dart';

class HomeGameCard extends StatelessWidget {
  final HomeGameModel game;
  final VoidCallback onTap;

  const HomeGameCard({
    super.key,
    required this.game,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                game.startColor,
                game.endColor,
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: game.endColor.withValues(alpha: 0.22),
                blurRadius: 13,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Positioned(
                  right: -18,
                  bottom: -22,
                  child: Icon(
                    game.icon,
                    size: context.widthPct(0.28).clamp(85.0, 125.0),
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(
                    context.widthPct(0.035).clamp(11.0, 17.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              game.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: context.scaledFont(15).clamp(
                                  13.0,
                                  17.0,
                                ),
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_outward_rounded,
                            color: AppColors.white.withValues(alpha: 0.8),
                            size: 17,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        game.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.82),
                          fontSize: context.scaledFont(10).clamp(
                            9.0,
                            12.0,
                          ),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          width: context.widthPct(0.16).clamp(53.0, 72.0),
                          height: context.widthPct(0.16).clamp(53.0, 72.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.17),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Icon(
                            game.icon,
                            color: game.iconColor,
                            size: context.scaledFont(34).clamp(
                              29.0,
                              39.0,
                            ),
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
      ),
    );
  }
}