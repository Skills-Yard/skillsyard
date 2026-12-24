import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/compiler_language.dart';
import '../provider/compiler_provider.dart';
import '../theme/compiler_theme.dart';
import 'language_badge.dart';

Future<CompilerLanguage?> showLanguagePicker(BuildContext context, CompilerLanguage current) {
  return showModalBottomSheet<CompilerLanguage>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text('Choose language', style: CompilerText.sans(17, weight: FontWeight.w700)),
            ),
            for (final language in CompilerLanguage.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: language == current ? context.ide.accentSoft : context.ide.surfaceRaised,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: language == current ? context.ide.borderStrong : context.ide.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).pop(language),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          LanguageBadgeTile(language: language, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(language.name, style: CompilerText.sans(15, weight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(language.runtime, style: CompilerText.mono(12)),
                              ],
                            ),
                          ),
                          if (language == current)
                            Icon(Icons.check_circle_rounded, color: context.ide.accent, size: 22),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Font family + size, plus quick code actions.
Future<void> showEditorSettingsSheet(
  BuildContext context, {
  required VoidCallback onReset,
  required VoidCallback onCopy,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final settings = ref.watch(editorSettingsProvider);
        final notifier = ref.read(editorSettingsProvider.notifier);

        Widget sectionLabel(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            text,
            style: CompilerText.sans(12, weight: FontWeight.w700, color: context.ide.textMuted),
          ),
        );

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Editor settings', style: CompilerText.sans(17, weight: FontWeight.w700)),
                const SizedBox(height: 20),
                sectionLabel('THEME'),
                const _ThemeModeSelector(),
                const SizedBox(height: 22),
                sectionLabel('FONT SIZE'),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.ide.surfaceRaised,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.ide.border),
                  ),
                  child: Row(
                    children: [
                      _StepButton(
                        label: 'A−',
                        onTap: settings.fontSize > EditorSettings.minFontSize
                            ? () => notifier.state = settings.copyWith(fontSize: settings.fontSize - 1)
                            : null,
                      ),
                      Expanded(
                        child: Text(
                          '${settings.fontSize.round()}px',
                          textAlign: TextAlign.center,
                          style: CompilerText.mono(15, color: context.ide.textPrimary, weight: FontWeight.w600),
                        ),
                      ),
                      _StepButton(
                        label: 'A+',
                        onTap: settings.fontSize < EditorSettings.maxFontSize
                            ? () => notifier.state = settings.copyWith(fontSize: settings.fontSize + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                sectionLabel('FONT'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final family in EditorSettings.fontFamilies)
                      ChoiceChip(
                        label: Text(family),
                        selected: family == settings.fontFamily,
                        onSelected: (_) => notifier.state = settings.copyWith(fontFamily: family),
                        labelStyle: CompilerText.mono(
                          13,
                          family: family,
                          color: family == settings.fontFamily ? context.ide.onAccent : context.ide.textPrimary,
                          weight: FontWeight.w600,
                        ),
                        selectedColor: context.ide.accent,
                        backgroundColor: context.ide.surfaceRaised,
                        showCheckmark: false,
                        side: BorderSide(
                          color: family == settings.fontFamily ? context.ide.accent : context.ide.border,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                sectionLabel('CODE'),
                _ActionRow(
                  icon: Icons.copy_rounded,
                  label: 'Copy code',
                  onTap: () {
                    Navigator.of(context).pop();
                    onCopy();
                  },
                ),
                const SizedBox(height: 8),
                _ActionRow(
                  icon: Icons.restart_alt_rounded,
                  label: 'Reset to starter code',
                  destructive: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    onReset();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<bool> confirmReset(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.ide.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.ide.border),
      ),
      title: Text('Reset code?', style: CompilerText.sans(18, weight: FontWeight.w700)),
      content: Text(
        'Your changes will be replaced with the starter template.',
        style: CompilerText.sans(14, color: context.ide.textSecondary, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel', style: CompilerText.sans(14, color: context.ide.textSecondary)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Reset',
            style: CompilerText.sans(14, weight: FontWeight.w700, color: context.ide.error),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.ide.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 56,
          height: 40,
          child: Center(
            child: Text(
              label,
              style: CompilerText.sans(
                15,
                weight: FontWeight.w700,
                color: onTap == null ? context.ide.textMuted : context.ide.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.label, required this.onTap, this.destructive = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.ide.error : context.ide.textPrimary;
    return Material(
      color: context.ide.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.ide.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CompilerText.sans(14.5, weight: FontWeight.w600, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// System / Light / Dark segmented choice for the compiler theme.
class _ThemeModeSelector extends ConsumerWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.ide;
    final mode = ref.watch(compilerThemeModeProvider);
    const options = [
      (ThemeMode.system, Icons.brightness_auto_rounded, 'System'),
      (ThemeMode.light, Icons.light_mode_rounded, 'Light'),
      (ThemeMode.dark, Icons.dark_mode_rounded, 'Dark'),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          for (final (value, icon, label) in options)
            Expanded(
              child: Semantics(
                selected: value == mode,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => ref.read(compilerThemeModeProvider.notifier).state = value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    decoration: BoxDecoration(
                      color: value == mode ? p.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 16, color: value == mode ? p.onAccent : p.textSecondary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CompilerText.sans(
                              13,
                              weight: FontWeight.w700,
                              color: value == mode ? p.onAccent : p.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
