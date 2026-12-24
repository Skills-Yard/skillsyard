import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/execution_result.dart';
import '../models/run_state.dart';
import '../theme/compiler_theme.dart';

/// Rounded dark card used for the editor, output and input areas.
class IdePanel extends StatelessWidget {
  const IdePanel({super.key, required this.child, this.color});

  final Widget child;

  /// Defaults to the palette surface.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? context.ide.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.ide.border),
      ),
      child: child,
    );
  }
}

class PanelHeader extends StatelessWidget {
  const PanelHeader({super.key, required this.icon, required this.title, this.trailing = const []});

  final IconData icon;
  final String title;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.ide.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: context.ide.surfaceRaised,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: context.ide.border),
            ),
            child: Icon(icon, size: 16, color: context.ide.accent),
          ),
          const SizedBox(width: 10),
          Text(title, style: CompilerText.sans(15, weight: FontWeight.w700)),
          const Spacer(),
          ...trailing,
        ],
      ),
    );
  }
}

class IdeIconButton extends StatelessWidget {
  const IdeIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      iconSize: 19,
      color: context.ide.textSecondary,
      disabledColor: context.ide.textMuted.withValues(alpha: 0.5),
      icon: Icon(icon),
    );
  }
}

class OutputPanel extends StatelessWidget {
  const OutputPanel({
    super.key,
    required this.state,
    required this.monoFamily,
    required this.fontSize,
    required this.onRetry,
    required this.onClear,
  });

  final RunState state;
  final String monoFamily;
  final double fontSize;
  final VoidCallback onRetry;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final canCopy = state is RunCompleted && state.plainText.isNotEmpty;

    return IdePanel(
      child: Column(
        children: [
          PanelHeader(
            icon: Icons.code_rounded,
            title: 'Output',
            trailing: [
              if (state is RunCompleted) _StatusChip(result: state.result),
              IdeIconButton(
                icon: Icons.copy_rounded,
                tooltip: 'Copy output',
                onPressed: canCopy
                    ? () {
                        Clipboard.setData(ClipboardData(text: state.plainText));
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(content: Text('Output copied')));
                      }
                    : null,
              ),
              IdeIconButton(
                icon: Icons.delete_sweep_outlined,
                tooltip: 'Clear output',
                onPressed: state is RunCompleted || state is RunFailed ? onClear : null,
              ),
            ],
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (state) {
                RunIdle() => const _TerminalReady(key: ValueKey('idle')),
                RunInProgress() => const _Running(key: ValueKey('running')),
                RunFailed(:final message) => _Failure(
                  key: const ValueKey('failed'),
                  message: message,
                  onRetry: onRetry,
                ),
                RunCompleted() => _ResultView(
                  key: ValueKey(state),
                  state: state,
                  monoFamily: monoFamily,
                  fontSize: fontSize,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.result});

  final ExecutionResult result;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = result.isSuccess
        ? (context.ide.accent, context.ide.accentSoft)
        : result.isTimeLimit
        ? (context.ide.warning, context.ide.warningSoft)
        : (context.ide.error, context.ide.errorSoft);
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            result.displayStatus,
            style: CompilerText.sans(11.5, weight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

class _TerminalReady extends StatelessWidget {
  const _TerminalReady({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '>_',
              style: CompilerText.mono(40, color: context.ide.textMuted, weight: FontWeight.w300),
            ),
            const SizedBox(height: 14),
            Text(
              'Terminal Ready',
              style: CompilerText.mono(18, color: context.ide.textPrimary, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                style: CompilerText.mono(13, color: context.ide.textSecondary, height: 1.6),
                children: [
                  const TextSpan(text: 'Tap '),
                  TextSpan(
                    text: 'Run',
                    style: CompilerText.mono(13, color: context.ide.accent, weight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' to execute your program.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Running extends StatelessWidget {
  const _Running({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.6)),
          const SizedBox(height: 16),
          Text('Compiling & running…', style: CompilerText.mono(14, color: context.ide.textPrimary)),
          const SizedBox(height: 6),
          Text('This usually takes a second or two', style: CompilerText.sans(12, color: context.ide.textMuted)),
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: context.ide.error),
            const SizedBox(height: 14),
            Text('Couldn\'t run your code', style: CompilerText.sans(16, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: CompilerText.sans(13, color: context.ide.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.ide.accent,
                side: BorderSide(color: context.ide.borderStrong),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({super.key, required this.state, required this.monoFamily, required this.fontSize});

  final RunCompleted state;
  final String monoFamily;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final result = state.result;
    final size = fontSize - 0.5;
    TextStyle mono(Color color) => CompilerText.mono(size, color: color, height: 1.55, family: monoFamily);

    final sections = <Widget>[];
    void addBlock(String? label, String text, Color color) {
      if (text.isEmpty) return;
      if (label != null) {
        sections.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label,
              style: CompilerText.sans(11, weight: FontWeight.w700, color: color),
            ),
          ),
        );
      }
      sections.add(SelectableText(text.trimRight(), style: mono(color)));
      sections.add(const SizedBox(height: 14));
    }

    addBlock('COMPILATION ERROR', result.compileOutput, context.ide.error);
    addBlock(null, result.stdout, context.ide.textPrimary);
    addBlock(result.stdout.isEmpty ? null : 'STDERR', result.stderr, context.ide.error);

    if (!result.hasAnyOutput) {
      if (result.isSuccess) {
        sections.add(
          Text(
            'Program finished with no output.',
            style: mono(context.ide.textMuted).copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (result.message.isNotEmpty) {
        addBlock(null, result.message, context.ide.warning);
      }
    }

    final hint = state.hint;
    if (hint != null) {
      sections.add(
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.ide.warningSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.ide.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 18, color: context.ide.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(hint, style: CompilerText.sans(12.5, color: context.ide.textPrimary, height: 1.45)),
              ),
            ],
          ),
        ),
      );
      sections.add(const SizedBox(height: 14));
    }

    final meta = [
      if (result.formattedTime != null) result.formattedTime!,
      if (result.formattedMemory != null) result.formattedMemory!,
    ];
    if (meta.isNotEmpty) {
      sections.add(
        Row(
          children: [
            Icon(Icons.timer_outlined, size: 14, color: context.ide.textMuted),
            const SizedBox(width: 6),
            Text(meta.join('  ·  '), style: CompilerText.mono(12, color: context.ide.textMuted)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: sections),
      ),
    );
  }
}

/// Program input (stdin), sent with the next run.
class InputPanel extends StatelessWidget {
  const InputPanel({super.key, required this.controller, required this.monoFamily, required this.fontSize});

  final TextEditingController controller;
  final String monoFamily;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return IdePanel(
      child: Column(
        children: [
          PanelHeader(
            icon: Icons.keyboard_alt_outlined,
            title: 'Input',
            trailing: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => IdeIconButton(
                  icon: Icons.backspace_outlined,
                  tooltip: 'Clear input',
                  onPressed: value.text.isEmpty ? null : controller.clear,
                ),
              ),
            ],
          ),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              smartQuotesType: SmartQuotesType.disabled,
              smartDashesType: SmartDashesType.disabled,
              textAlignVertical: TextAlignVertical.top,
              style: CompilerText.mono(fontSize, color: context.ide.textPrimary, height: 1.55, family: monoFamily),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.ide.editor,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                hintText: 'Values your program reads (input(), cin, Scanner…)\nOne per line.',
                hintStyle: CompilerText.sans(13, color: context.ide.textMuted, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
