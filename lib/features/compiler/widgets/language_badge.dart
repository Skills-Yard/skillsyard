import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/compiler_language.dart';
import '../theme/compiler_theme.dart';

/// Brand-coloured glyph for a language, drawn in code (no image assets).
class LanguageBadge extends StatelessWidget {
  const LanguageBadge({super.key, required this.language, this.size = 32});

  final CompilerLanguage language;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);
    TextStyle glyph(Color color, double factor, {FontWeight weight = FontWeight.w800}) => GoogleFonts.plusJakartaSans(
      fontSize: size * factor,
      fontWeight: weight,
      color: color,
      height: 1,
      letterSpacing: -0.5,
    );

    final (Decoration decoration, Widget child) = switch (language) {
      CompilerLanguage.python => (
        BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3776AB), Color(0xFF3776AB), Color(0xFFFFD43B), Color(0xFFFFD43B)],
            stops: [0, 0.5, 0.5, 1],
          ),
        ),
        Text(
          'Py',
          style: glyph(Colors.white, 0.42).copyWith(shadows: const [Shadow(color: Color(0x88000000), blurRadius: 3)]),
        ),
      ),
      CompilerLanguage.javascript => (
        BoxDecoration(color: const Color(0xFFF7DF1E), borderRadius: radius),
        Align(
          alignment: const Alignment(0.75, 0.8),
          child: Text('JS', style: glyph(const Color(0xFF1A1A1A), 0.4)),
        ),
      ),
      CompilerLanguage.java => (
        BoxDecoration(color: const Color(0xFFFFF4E8), borderRadius: radius),
        Icon(Icons.coffee_rounded, size: size * 0.62, color: const Color(0xFFE76F00)),
      ),
      CompilerLanguage.cpp => (
        BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF659AD2), Color(0xFF00599C)],
          ),
        ),
        Text('C++', style: glyph(Colors.white, 0.32)),
      ),
      CompilerLanguage.html => (
        BoxDecoration(color: const Color(0xFFE44D26), borderRadius: radius),
        Text('5', style: glyph(Colors.white, 0.56, weight: FontWeight.w900)),
      ),
      CompilerLanguage.sql => (
        BoxDecoration(color: const Color(0xFF0B3442), borderRadius: radius),
        Icon(Icons.storage_rounded, size: size * 0.58, color: const Color(0xFF22D3EE)),
      ),
    };

    return Container(width: size, height: size, alignment: Alignment.center, decoration: decoration, child: child);
  }
}

/// Badge sitting inside the dark rounded tile used on cards and lists.
class LanguageBadgeTile extends StatelessWidget {
  const LanguageBadgeTile({super.key, required this.language, this.size = 54});

  final CompilerLanguage language;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.ide.surfaceRaised,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: context.ide.border),
      ),
      child: LanguageBadge(language: language, size: size * 0.6),
    );
  }
}
