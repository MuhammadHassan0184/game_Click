import 'package:flutter/material.dart';

import 'package:gameclick/Config/Colors/app_colors.dart';
import 'package:gameclick/Utils/mediaquery_extension.dart';

class HomeSectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const HomeSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: context.scaledFont(20).clamp(18.0, 23.0),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: context.scaledFont(11).clamp(10.0, 13.0),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.sports_esports_rounded,
          color: AppColors.primaryLight,
          size: 22,
        ),
      ],
    );
  }
}