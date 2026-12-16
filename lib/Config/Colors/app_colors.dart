import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF100D2A);
  static const Color backgroundLight = Color(0xFF191442);

  static const Color surface = Color(0xFF211B4B);
  static const Color surfaceLight = Color(0xFF2D265D);

  static const Color primary = Color(0xFF7565F5);
  static const Color primaryLight = Color(0xFF9A8CFF);

  static const Color accent = Color(0xFF65E9BD);

  static const Color white = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB9B2DF);
  static const Color textMuted = Color(0xFF827BAE);

  static const Color orange = Color(0xFFFFA52F);
  static const Color green = Color(0xFF55D99B);
  static const Color pink = Color(0xFFDC69E9);
  static const Color blue = Color(0xFF399BFF);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF171044),
      Color(0xFF100D2A),
      Color(0xFF0C0A22),
    ],
  );

  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8C71FF),
      Color(0xFF5938D8),
    ],
  );
}