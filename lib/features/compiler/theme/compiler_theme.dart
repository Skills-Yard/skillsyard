import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours for the compiler screens, in a dark variant (mirrors the
/// SkillsYard web code environment) and a light variant.
///
/// Read it with `context.ide` anywhere below [CompilerTheme].
@immutable
class CompilerPalette extends ThemeExtension<CompilerPalette> {
  const CompilerPalette({
    required this.brightness,
    required this.background,
    required this.backgroundGlow,
    required this.gridLine,
    required this.surface,
    required this.surfaceRaised,
    required this.editor,
    required this.border,
    required this.borderStrong,
    required this.cardShadow,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.selection,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.error,
    required this.errorSoft,
    required this.warning,
    required this.warningSoft,
    required this.synComment,
    required this.synKeyword,
    required this.synBuiltin,
    required this.synFunction,
    required this.synType,
    required this.synString,
    required this.synNumber,
    required this.synBracket,
    required this.synTag,
    required this.synAttribute,
    required this.synMeta,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundGlow;
  final Color gridLine;
  final Color surface;
  final Color surfaceRaised;
  final Color editor;
  final Color border;
  final Color borderStrong;
  final Color cardShadow;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color selection;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color error;
  final Color errorSoft;
  final Color warning;
  final Color warningSoft;
  final Color synComment;
  final Color synKeyword;
  final Color synBuiltin;
  final Color synFunction;
  final Color synType;
  final Color synString;
  final Color synNumber;
  final Color synBracket;
  final Color synTag;
  final Color synAttribute;
  final Color synMeta;

  bool get isDark => brightness == Brightness.dark;

  static const dark = CompilerPalette(
    brightness: Brightness.dark,
    background: Color(0xFF070F0D),
    backgroundGlow: Color(0xFF0C2A20),
    gridLine: Color(0x0AFFFFFF),
    surface: Color(0xFF0E1816),
    surfaceRaised: Color(0xFF13201D),
    editor: Color(0xFF09110F),
    border: Color(0xFF1B2F29),
    borderStrong: Color(0xFF22584A),
    cardShadow: Color(0xFF1A5C47),
    accent: Color(0xFF34D399),
    accentSoft: Color(0x1F34D399),
    onAccent: Color(0xFF04140E),
    selection: Color(0x5534D399),
    textPrimary: Color(0xFFE8EEF2),
    textSecondary: Color(0xFF9AABB6),
    textMuted: Color(0xFF5E707A),
    error: Color(0xFFF87171),
    errorSoft: Color(0x1FF87171),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x1FFBBF24),
    synComment: Color(0xFF6B7D8F),
    synKeyword: Color(0xFF34D399),
    synBuiltin: Color(0xFF6EE7B7),
    synFunction: Color(0xFFC4B5FD),
    synType: Color(0xFF5EEAD4),
    synString: Color(0xFF7DD3FC),
    synNumber: Color(0xFFFDBA74),
    synBracket: Color(0xFFFACC15),
    synTag: Color(0xFF34D399),
    synAttribute: Color(0xFFC4B5FD),
    synMeta: Color(0xFFF472B6),
  );

  static const light = CompilerPalette(
    brightness: Brightness.light,
    background: Color(0xFFF5F8F7),
    backgroundGlow: Color(0xFFDDF4E9),
    gridLine: Color(0x0A0F1A17),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF1F5F3),
    editor: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8E5),
    borderStrong: Color(0xFFA7DCC4),
    cardShadow: Color(0xFFBFE6D3),
    accent: Color(0xFF0E9F6E),
    accentSoft: Color(0x170E9F6E),
    onAccent: Color(0xFFFFFFFF),
    selection: Color(0x400E9F6E),
    textPrimary: Color(0xFF0F1A17),
    textSecondary: Color(0xFF4A5A56),
    textMuted: Color(0xFF8A9893),
    error: Color(0xFFDC2626),
    errorSoft: Color(0x14DC2626),
    warning: Color(0xFFB45309),
    warningSoft: Color(0x1AF59E0B),
    synComment: Color(0xFF6A737D),
    synKeyword: Color(0xFF047857),
    synBuiltin: Color(0xFF0F766E),
    synFunction: Color(0xFF6F42C1),
    synType: Color(0xFF0E7490),
    synString: Color(0xFF0550AE),
    synNumber: Color(0xFFB45309),
    synBracket: Color(0xFFA16207),
    synTag: Color(0xFF047857),
    synAttribute: Color(0xFF6F42C1),
    synMeta: Color(0xFFBE185D),
  );

  SystemUiOverlayStyle get overlayStyle => (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: background,
    systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
  );

  @override
  CompilerPalette copyWith() => this;

  // Switching is instant (no tween between variants).
  @override
  CompilerPalette lerp(CompilerPalette? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension CompilerPaletteContext on BuildContext {
  /// The active compiler palette; falls back to dark outside [CompilerTheme].
  CompilerPalette get ide => Theme.of(this).extension<CompilerPalette>() ?? CompilerPalette.dark;
}

/// Theme choice for the compiler screens. Starts in dark mode; the user can
/// flip it with [CompilerThemeToggle].
final compilerThemeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class CompilerText {
  CompilerText._();

  static TextStyle display(double size, {Color? color}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w600, color: color, height: 1.15, letterSpacing: -0.4);

  static TextStyle sans(double size, {FontWeight weight = FontWeight.w500, Color? color, double? height}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: weight, color: color, height: height);

  static TextStyle mono(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    String family = 'Source Code Pro',
  }) => GoogleFonts.getFont(family, fontSize: size, fontWeight: weight, color: color, height: height);
}

/// Wraps the compiler screens so everything inside — including sheets,
/// dialogs and snackbars — uses the light or dark IDE palette.
class CompilerTheme extends ConsumerWidget {
  const CompilerTheme({super.key, required this.child});

  final Widget child;

  static CompilerPalette resolve(ThemeMode mode, Brightness platform) => switch (mode) {
    ThemeMode.light => CompilerPalette.light,
    ThemeMode.dark => CompilerPalette.dark,
    ThemeMode.system => platform == Brightness.dark ? CompilerPalette.dark : CompilerPalette.light,
  };

  static ThemeData data(ThemeData base, CompilerPalette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: p.brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      surface: p.surface,
      onSurface: p.textPrimary,
      error: p.error,
    );
    return base.copyWith(
      brightness: p.brightness,
      colorScheme: scheme,
      extensions: [p],
      scaffoldBackgroundColor: p.background,
      canvasColor: p.surface,
      dividerColor: p.border,
      textTheme: base.textTheme.apply(bodyColor: p.textPrimary, displayColor: p.textPrimary),
      iconTheme: IconThemeData(color: p.textPrimary),
      // The app-wide theme fills text fields with a light grey; inside the
      // IDE they must sit transparently on the panel colour instead.
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: Colors.transparent,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        hintStyle: TextStyle(color: p.textMuted),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.selection,
        selectionHandleColor: p.accent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surface,
        showDragHandle: true,
        dragHandleColor: p.textMuted,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.surface, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.isDark ? p.surfaceRaised : p.textPrimary,
        contentTextStyle: CompilerText.sans(13.5, color: p.isDark ? p.textPrimary : Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.isDark ? p.borderStrong : Colors.transparent),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.isDark ? p.surfaceRaised : p.textPrimary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.isDark ? p.border : Colors.transparent),
        ),
        textStyle: CompilerText.sans(12, color: p.isDark ? p.textPrimary : Colors.white),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = resolve(ref.watch(compilerThemeModeProvider), MediaQuery.platformBrightnessOf(context));
    final theme = data(Theme.of(context), palette);
    return AnimatedTheme(
      data: theme,
      duration: const Duration(milliseconds: 200),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: palette.overlayStyle,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: palette.textPrimary),
          child: child,
        ),
      ),
    );
  }
}

/// Sun / moon button that flips between light and dark.
class CompilerThemeToggle extends ConsumerWidget {
  const CompilerThemeToggle({super.key, this.size = 42, this.compact = false});

  final double size;

  /// Borderless, transparent variant for dense bars.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.ide;
    return Tooltip(
      message: p.isDark ? 'Switch to light theme' : 'Switch to dark theme',
      child: Material(
        color: compact ? Colors.transparent : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: compact ? BorderSide.none : BorderSide(color: p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            ref.read(compilerThemeModeProvider.notifier).state = p.isDark ? ThemeMode.light : ThemeMode.dark;
          },
          child: SizedBox(
            width: size,
            height: size,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween(begin: 0.75, end: 1.0).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                p.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey(p.isDark),
                size: compact ? 17 : 20,
                color: p.isDark ? p.warning : p.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft radial green glow with a faint grid, like the web hero background.
class CompilerBackground extends StatelessWidget {
  const CompilerBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.ide;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.background,
        gradient: RadialGradient(
          center: const Alignment(-0.9, -1.0),
          radius: 1.4,
          colors: [p.backgroundGlow, p.background],
        ),
      ),
      child: CustomPaint(painter: _GridPainter(p.gridLine), child: child),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => oldDelegate.color != color;
}
