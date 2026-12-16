import 'package:flutter/material.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback onSettingsTap;

  const HomeHeader({super.key, required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    final isSmall = context.screenWidth < 360;

    return Row(
      children: [
        Container(
          width: context.widthPct(0.135).clamp(46.0, 58.0),
          height: context.widthPct(0.135).clamp(46.0, 58.0),
          decoration: BoxDecoration(
            gradient: AppColors.purpleGradient,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            Icons.sports_esports_rounded,
            color: AppColors.white,
            size: context.scaledFont(29).clamp(25.0, 32.0),
          ),
        ),
        SizedBox(width: context.widthPct(0.035)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: context.scaledFont(23).clamp(20.0, 27.0),
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Game ',
                      style: TextStyle(color: AppColors.white),
                    ),
                    TextSpan(
                      text: 'Click',
                      style: TextStyle(color: AppColors.accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isSmall ? 'Let’s play!' : 'Let’s play something fun!',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: context.scaledFont(12).clamp(11.0, 14.0),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Material(
        //   color: AppColors.surface,
        //   borderRadius: BorderRadius.circular(16),
        //   child: InkWell(
        //     onTap: onSettingsTap,
        //     borderRadius: BorderRadius.circular(16),
        //     child: Container(
        //       width: 48,
        //       height: 48,
        //       decoration: BoxDecoration(
        //         borderRadius: BorderRadius.circular(16),
        //         border: Border.all(
        //           color: AppColors.primary.withValues(alpha: 0.35),
        //         ),
        //       ),
        //       child: const Icon(
        //         Icons.settings_rounded,
        //         color: AppColors.primaryLight,
        //         size: 23,
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
