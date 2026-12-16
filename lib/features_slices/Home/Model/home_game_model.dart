import 'package:flutter/material.dart';

class HomeGameModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color startColor;
  final Color endColor;
  final Color iconColor;

  const HomeGameModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.startColor,
    required this.endColor,
    required this.iconColor,
  });
}