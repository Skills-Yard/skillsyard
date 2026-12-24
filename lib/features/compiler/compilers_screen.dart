import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/responsive.dart';
import 'code_editor_screen.dart';
import 'models/compiler_language.dart';
import 'theme/compiler_theme.dart';
import 'widgets/language_badge.dart';

/// Entry point of the online compilers: pick a language to open its editor.
class CompilersScreen extends StatelessWidget {
  const CompilersScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const CompilerTheme(child: CompilersScreen()));

  void _open(BuildContext context, CompilerLanguage language) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(CodeEditorScreen.route(language));
  }

  @override
  Widget build(BuildContext context) {
    // Phones: 2 × 3 grid of tiles. Tablet / desktop: 3 × 2, like the web.
    final columns = context.responsiveValue(mobile: 2, tablet: 3, desktop: 3);
    final horizontal = context.responsiveValue<double>(mobile: 16, tablet: 32, desktop: 48);
    final compactCards = !context.isDesktop;
    // Grow tiles with the system font size so text never clips.
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final cardExtent = compactCards ? 104 + 52 * textScale : 66 + 30 * textScale;

    // CompilerTheme is applied by [route], above this widget.
    return Scaffold(
      backgroundColor: context.ide.background,
      body: CompilerBackground(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                          ),
                          const Spacer(),
                          const CompilerThemeToggle(),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 28),
                    sliver: SliverToBoxAdapter(child: _Hero(compact: context.isMobile)),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: compactCards ? 12 : 16,
                        mainAxisExtent: cardExtent,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final language = CompilerLanguage.values[index];
                        return _CompilerCard(
                          language: language,
                          compact: compactCards,
                          onTap: () => _open(context, language),
                        );
                      }, childCount: CompilerLanguage.values.length),
                    ),
                  ),
                  // SliverToBoxAdapter(
                  //   child: Padding(
                  //     padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         Icon(Icons.bolt_rounded, size: 15, color: context.ide.textMuted),
                  //         const SizedBox(width: 4),
                  //         Flexible(
                  //           child: Text(
                  //             'Powered by Judge0 · code runs in a secure sandbox',
                  //             textAlign: TextAlign.center,
                  //             style: CompilerText.sans(12, color: context.ide.textMuted),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 34.0 : 52.0;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: context.ide.accentSoft.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: context.ide.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.code_rounded, size: 16, color: context.ide.accent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'SkillsYard Interactive Code Environment',
                  overflow: TextOverflow.ellipsis,
                  style: CompilerText.sans(12.5, weight: FontWeight.w700, color: context.ide.accent),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Online ', style: CompilerText.display(titleSize)),
              TextSpan(
                text: 'Compilers\n& IDE',
                style: CompilerText.display(titleSize, color: context.ide.accent),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Write, execute, and preview code right on your phone. '
            'Choose a language to start coding instantly with zero setup.',
            textAlign: TextAlign.center,
            style: CompilerText.sans(
              compact ? 14.5 : 16,
              weight: FontWeight.w400,
              color: context.ide.textSecondary,
              height: 1.55,
            ),
          ),
        ),
      ],
    );
  }
}

/// Card with the chunky green bottom edge from the web design; it presses
/// down when tapped. [compact] stacks the content vertically so it fits a
/// half-width grid tile on phones.
class _CompilerCard extends StatefulWidget {
  const _CompilerCard({required this.language, required this.onTap, this.compact = false});

  final CompilerLanguage language;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<_CompilerCard> createState() => _CompilerCardState();
}

class _CompilerCardState extends State<_CompilerCard> {
  bool _pressed = false;

  static const double _depth = 4;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  Widget _arrow(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: context.ide.borderStrong, width: 1.4),
    ),
    child: Icon(Icons.arrow_forward_rounded, size: size * 0.5, color: context.ide.accent),
  );

  Widget _compactContent(CompilerLanguage language) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LanguageBadgeTile(language: language, size: 46),
            const Spacer(),
            _arrow(32),
          ],
        ),
        const Spacer(),
        Text(
          language.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: CompilerText.sans(15, weight: FontWeight.w700, height: 1.25),
        ),
        const SizedBox(height: 4),
        Text(
          language.runtime,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: CompilerText.mono(12, color: context.ide.textSecondary),
        ),
      ],
    );
  }

  Widget _wideContent(CompilerLanguage language) {
    return Row(
      children: [
        LanguageBadgeTile(language: language, size: 54),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                language.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CompilerText.sans(17, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(language.runtime, style: CompilerText.mono(13, color: context.ide.textSecondary)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _arrow(40),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    return Semantics(
      button: true,
      label: '${language.title}, ${language.runtime}',
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(top: _pressed ? _depth : 0, bottom: _pressed ? 0 : _depth),
          padding: widget.compact
              ? const EdgeInsets.fromLTRB(14, 14, 14, 14)
              : const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _pressed ? context.ide.surfaceRaised : context.ide.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.ide.borderStrong, width: 1.4),
            boxShadow: [BoxShadow(color: context.ide.cardShadow, offset: Offset(0, _pressed ? 0 : _depth))],
          ),
          child: widget.compact ? _compactContent(language) : _wideContent(language),
        ),
      ),
    );
  }
}
