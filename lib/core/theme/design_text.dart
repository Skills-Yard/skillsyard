import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/responsive.dart';

/// Colours shared by the screens built from the Figma file.
class DesignColors {
  DesignColors._();

  static const ink = Color(0xFF2D2D2D);
  static const muted = Color(0xFF666666);
  static const faint = Color(0xFFCCCCCC);
  static const line = Color(0xFFF4F4F4);
  static const green = Color(0xFF008A59);
  static const darkGreen = Color(0xFF14754A);

  /// The design's green buttons and pills.
  static const greenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4CD79A), Color(0xFF0D643E)],
  );
}

/// League Spartan, the design's main font. Sizes are in design px. The spacing
/// is set because the theme's own would otherwise be added.
TextStyle spartan(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color color = DesignColors.ink,
  double height = 1,
}) => GoogleFonts.leagueSpartan(
  fontSize: context.scale(size),
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: 0,
);

/// Poppins, used on the cards the design takes from skillsyard.com.
TextStyle poppins(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color color = const Color(0xFF1F2937),
  double height = 1.4,
  FontStyle? fontStyle,
  double letterSpacing = 0,
}) => GoogleFonts.poppins(
  fontSize: context.scale(size),
  fontWeight: weight,
  fontStyle: fontStyle,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);
