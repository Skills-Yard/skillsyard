import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle _display({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.fraunces(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle _sans({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle headline1 = _display(fontSize: 28, fontWeight: FontWeight.w600);
  static TextStyle headline2 = _display(fontSize: 22, fontWeight: FontWeight.w600);
  static TextStyle subHeading = _sans(fontSize: 16, fontWeight: FontWeight.w600);

  static TextStyle bodyText1 = _sans(fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle bodyText2 = _sans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static TextStyle bodyText3 = _sans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  // Semantic aliases used across the screens — all resolve back to the
  // styles above.
  static TextStyle h1 = headline1;
  static TextStyle h2 = headline2;
  static TextStyle h3 = subHeading;
  static TextStyle subtitle = bodyText2;
  static TextStyle body = bodyText1;
  static TextStyle bodyMuted = bodyText2;
  static TextStyle caption = bodyText3;

  static TextStyle button = _sans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.onDark,
  );

  static TextStyle link = _sans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.accent,
  );

}
