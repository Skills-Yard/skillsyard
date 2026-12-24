import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color black = Color(0xFF17181A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color purple = Color(0xFF7B61FF);
  static const Color purpleLight = Color(0xFFEFEBFF);
  static const Color darkGray = Color(0xFF6B6D75);
  static const Color midGray = Color(0xFF9A9CA5);
  static const Color lightGray = Color(0xFFE4E5E9);
  static const Color offWhite = Color(0xFFF6F6F8);
  static const Color success = Color(0xFF1FA35C);
  static const Color error = Color(0xFFE0473F);

  // Semantic roles — tints/blends of the palette above only.
  static const Color background = white;
  static const Color surface = white;
  static const Color surfaceMuted = offWhite;

  static const Color accent = primary;
  static const Color accentSurface = purpleLight;

  static const Color textPrimary = black;
  static const Color textSecondary = darkGray;
  static const Color textMuted = midGray;
  static const Color onDark = white;

  static const Color border = lightGray;
  static const Color divider = lightGray;

  static const Color primary = Color(0xFF4DB586);
  static const Color primarySurface = Color(0xFF4DB586);
}
