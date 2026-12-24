import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/judge0_api.dart';
import 'data/stdin_support.dart';
import 'editor/code_editing_controller.dart';
import 'editor/code_editor.dart';
import 'models/compiler_language.dart';
import 'models/execution_result.dart';
import 'models/run_state.dart';
import 'provider/compiler_provider.dart';
import 'theme/compiler_theme.dart';
import 'widgets/compiler_sheets.dart';
import 'widgets/html_preview_panel.dart';
import 'widgets/language_badge.dart';
import 'widgets/panels.dart';
import 'widgets/symbol_toolbar.dart';

class CodeEditorScreen extends ConsumerStatefulWidget {
  const CodeEditorScreen({super.key, required this.language});

  final CompilerLanguage language;

  static Route<void> route(CompilerLanguage language, {bool instant = false}) {
    Widget page() => CompilerTheme(child: CodeEditorScreen(language: language));
    if (!instant) return MaterialPageRoute(builder: (_) => page());
    // Switching language swaps the screen in place with a quick fade.
    return PageRouteBuilder(
      pageBuilder: (_, _, _) => page(),
      transitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  ConsumerState<CodeEditorScreen> createState() => _CodeEditorScreenState();
}

enum _Pane { code, input, output, preview }

class _CodeEditorScreenState extends ConsumerState<CodeEditorScreen> {
  late final CodeEditingController _code;
  late final TextEditingController _stdin;
  final _editorFocus = FocusNode(debugLabel: 'code-editor');
  final _undo = UndoHistoryController();

  RunState _runState = const RunIdle();
  CancelToken? _cancelToken;
  _Pane _pane = _Pane.code;

  String _previewHtml = '';
  int _previewRevision = 0;

  CompilerLanguage get _language => widget.language;
  CompilerDrafts get _drafts => ref.read(compilerDraftsProvider);
  bool get _isRunning => _runState is RunInProgress;

  List<_Pane> get _phonePanes => _language.isPreview
      ? const [_Pane.code, _Pane.preview]
      : [_Pane.code, if (_language.supportsStdin) _Pane.input, _Pane.output];

  @override
  void initState() {
    super.initState();
    final drafts = ref.read(compilerDraftsProvider);
    _code = CodeEditingController(text: drafts.codeFor(_language), language: _language);
    _stdin = TextEditingController(text: drafts.stdinFor(_language));
    _code.addListener(_saveCode);
    _stdin.addListener(_saveStdin);
    _editorFocus.addListener(_onEditorFocusChanged);
    if (_language.isPreview) _previewHtml = _code.text;
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    _code.removeListener(_saveCode);
    _stdin.removeListener(_saveStdin);
    _editorFocus.removeListener(_onEditorFocusChanged);
    _code.dispose();
    _stdin.dispose();
    _editorFocus.dispose();
    _undo.dispose();
    super.dispose();
  }

  void _saveCode() => _drafts.saveCode(_language, _code.text);
  void _saveStdin() => _drafts.saveStdin(_language, _stdin.text);
  void _onEditorFocusChanged() => setState(() {});

  // ---------------------------------------------------------------- actions

  Future<void> _run() async {
    if (_isRunning) {
      _cancelToken?.cancel();
      setState(() => _runState = const RunIdle());
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    if (_language.isPreview) {
      setState(() {
        _previewHtml = _code.text;
        _previewRevision++;
        _pane = _Pane.preview;
      });
      return;
    }

    if (_code.text.trim().isEmpty) {
      _toast('Write some code first, then tap Run.');
      return;
    }

    HapticFeedback.lightImpact();
    final cancelToken = _cancelToken = CancelToken();
    setState(() {
      _runState = const RunInProgress();
      _pane = _Pane.output;
    });

    RunState next;
    try {
      final result = await ref
          .read(judge0ApiProvider)
          .execute(
            languageId: _language.judge0Id!,
            sourceCode: StdinSupport.prepareSource(_language, _code.text),
            stdin: _language.supportsStdin ? StdinSupport.normalize(_stdin.text) : '',
            cancelToken: cancelToken,
          );
      next = RunCompleted(result, hint: _hintFor(result));
      HapticFeedback.selectionClick();
    } on CompilerCancelled {
      return;
    } on CompilerException catch (e) {
      next = RunFailed(e.message);
    } catch (_) {
      next = const RunFailed('Something went wrong while running your code.');
    }
    if (!mounted || cancelToken.isCancelled) return;
    setState(() => _runState = next);
  }

  /// Learner-friendly explanations for the most common beginner failures.
  String? _hintFor(ExecutionResult result) {
    final errors = '${result.stderr}\n${result.compileOutput}';
    final noInput = _stdin.text.trim().isEmpty;
    if (_language.supportsStdin) {
      final ranOutOfInput = RegExp(r'EOFError|NoSuchElementException|EOF when reading').hasMatch(errors) ||
          (_language == CompilerLanguage.javascript &&
              RegExp(r'\bprompt\s*\(').hasMatch(_code.text) &&
              RegExp(r"TypeError: Cannot read propert(y|ies) .*of null|of null \(reading").hasMatch(errors));
      if (ranOutOfInput) {
        return noInput
            ? 'Your program is waiting for input. Add values in the Input tab '
                  '(one per line) and run again.'
            : 'Your program asked for more values than the Input tab has. '
                  'Add the missing values, one per line, and run again.';
      }
      if (!noInput) {
        if (RegExp(r'ValueError: (invalid literal for int|could not convert string to float)').hasMatch(errors)) {
          return 'A value in the Input tab isn\'t a number where your code expects one. '
              'Put each value on its own line, or use input().split() to read several values from one line.';
        }
        if (RegExp(r'InputMismatchException|NumberFormatException').hasMatch(errors)) {
          return 'A value in the Input tab doesn\'t match the type your code reads '
              '(e.g. text where nextInt() expects a number). Check the order and type of your inputs.';
        }
      }
    }
    if (_language == CompilerLanguage.java &&
        result.isCompileError &&
        !RegExp(r'class\s+Main\b').hasMatch(_code.text)) {
      return 'Java code runs as Main.java here — name your public class "Main".';
    }
    if (result.isTimeLimit) {
      return noInput && _language.supportsStdin
          ? 'Time limit exceeded. Check for infinite loops, or add the input your program expects.'
          : 'Time limit exceeded. Check for infinite loops or very slow logic.';
    }
    return null;
  }

  void _insert(String text) {
    final value = _code.value;
    final selection = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: value.text.length);
    _code.value = value.replaced(selection, text);
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _code.text));
    _toast('Code copied to clipboard');
  }

  Future<void> _reset() async {
    if (_code.text == _language.template) return;
    if (!await confirmReset(context) || !mounted) return;
    _code.value = TextEditingValue(text: _language.template, selection: const TextSelection.collapsed(offset: 0));
    setState(() => _runState = const RunIdle());
  }

  Future<void> _switchLanguage() async {
    final picked = await showLanguagePicker(context, _language);
    if (picked == null || picked == _language || !mounted) return;
    Navigator.of(context).pushReplacement(CodeEditorScreen.route(picked, instant: true));
  }

  void _openSettings() => showEditorSettingsSheet(context, onReset: _reset, onCopy: _copyCode);

  void _selectPane(_Pane pane) {
    if (pane == _pane) return;
    HapticFeedback.selectionClick();
    // Opening the preview tab renders the latest code straight away.
    if (pane == _Pane.preview && _previewHtml != _code.text) {
      _previewHtml = _code.text;
      _previewRevision++;
    }
    if (pane != _Pane.code) FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _pane = pane);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(editorSettingsProvider);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showSymbols = keyboardOpen && _editorFocus.hasFocus;

    // CompilerTheme is applied by [route], above this widget, so `context`
    // here (and in sheets/dialogs opened from it) already sees the palette.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _cancelToken?.cancel();
      },
      child: Scaffold(
        backgroundColor: context.ide.background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: !showSymbols,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 840;
              return Column(
                children: [
                  _TopBar(
                    language: _language,
                    wide: wide,
                    isRunning: _isRunning,
                    fontSize: settings.fontSize,
                    onBack: () => Navigator.of(context).maybePop(),
                    onLanguageTap: _switchLanguage,
                    onSettings: _openSettings,
                    onRun: _run,
                    onFontSize: (size) =>
                        ref.read(editorSettingsProvider.notifier).state = settings.copyWith(fontSize: size),
                  ),
                  if (!wide)
                    _PaneTabs(
                      panes: _phonePanes,
                      selected: _pane,
                      language: _language,
                      runState: _runState,
                      onSelect: _selectPane,
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(wide ? 20 : 12, wide ? 4 : 10, wide ? 20 : 12, showSymbols ? 8 : 12),
                      child: wide ? _wideBody(settings) : _phoneBody(settings),
                    ),
                  ),
                  if (showSymbols)
                    SymbolToolbar(
                      language: _language,
                      undoController: _undo,
                      onInsert: _insert,
                      onTab: () => _insert(_language.indentUnit),
                      onDismissKeyboard: () => FocusManager.instance.primaryFocus?.unfocus(),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _phoneBody(EditorSettings settings) {
    final panes = _phonePanes;
    final index = panes.indexOf(_pane).clamp(0, panes.length - 1);
    return IndexedStack(
      index: index,
      sizing: StackFit.expand,
      children: [for (final pane in panes) _paneWidget(pane, settings)],
    );
  }

  Widget _wideBody(EditorSettings settings) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 11, child: _paneWidget(_Pane.code, settings)),
        const SizedBox(width: 16),
        Expanded(
          flex: 9,
          child: _language.isPreview
              ? _paneWidget(_Pane.preview, settings)
              : Column(
                  children: [
                    Expanded(child: _paneWidget(_Pane.output, settings)),
                    if (_language.supportsStdin) ...[
                      const SizedBox(height: 14),
                      SizedBox(height: 180, child: _paneWidget(_Pane.input, settings)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _paneWidget(_Pane pane, EditorSettings settings) {
    switch (pane) {
      case _Pane.code:
        return _EditorPanel(
          language: _language,
          controller: _code,
          focusNode: _editorFocus,
          undoController: _undo,
          settings: settings,
          onCopy: _copyCode,
          onReset: _reset,
          onSettings: _openSettings,
          onRunShortcut: _run,
        );
      case _Pane.input:
        return InputPanel(controller: _stdin, monoFamily: settings.fontFamily, fontSize: settings.fontSize);
      case _Pane.output:
        return OutputPanel(
          state: _runState,
          monoFamily: settings.fontFamily,
          fontSize: settings.fontSize,
          onRetry: _run,
          onClear: () => setState(() => _runState = const RunIdle()),
        );
      case _Pane.preview:
        return HtmlPreviewPanel(html: _previewHtml, revision: _previewRevision);
    }
  }
}

// ---------------------------------------------------------------- top bar

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.language,
    required this.wide,
    required this.isRunning,
    required this.fontSize,
    required this.onBack,
    required this.onLanguageTap,
    required this.onSettings,
    required this.onRun,
    required this.onFontSize,
  });

  final CompilerLanguage language;
  final bool wide;
  final bool isRunning;
  final double fontSize;
  final VoidCallback onBack;
  final VoidCallback onLanguageTap;
  final VoidCallback onSettings;
  final VoidCallback onRun;
  final ValueChanged<double> onFontSize;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.ide.border)),
      ),
      child: Row(
        children: [
          _PillButton(
            onTap: onBack,
            tooltip: 'All compilers',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chevron_left_rounded, size: 22, color: context.ide.textPrimary),
                if (wide) ...[
                  const SizedBox(width: 2),
                  Text('All Compilers', style: CompilerText.sans(14, weight: FontWeight.w700)),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _PillButton(
              onTap: onLanguageTap,
              tooltip: 'Change language',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LanguageBadge(language: language, size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      narrow ? language.name : (language.isPreview ? language.name : language.runtime),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CompilerText.sans(14, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: context.ide.textSecondary),
                ],
              ),
            ),
          ),
          if (wide) ...[const SizedBox(width: 8), _FontSizeControl(fontSize: fontSize, onChanged: onFontSize)],
          const Spacer(),
          if (wide)
            _PillButton(
              onTap: onSettings,
              tooltip: 'Editor settings',
              child: Icon(Icons.tune_rounded, size: 20, color: context.ide.textPrimary),
            ),
          if (wide) const SizedBox(width: 10) else const SizedBox(width: 8),
          // Phones show the toggle in the editor status bar instead (space).
          if (wide) ...[const CompilerThemeToggle(), const SizedBox(width: 10)],
          _RunButton(language: language, isRunning: isRunning, onTap: onRun),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.child, required this.onTap, required this.tooltip});

  final Widget child;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: context.ide.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: context.ide.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 42,
            constraints: const BoxConstraints(minWidth: 42),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _FontSizeControl extends StatelessWidget {
  const _FontSizeControl({required this.fontSize, required this.onChanged});

  final double fontSize;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget step(String label, double delta, bool enabled) => InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: enabled ? () => onChanged(fontSize + delta) : null,
      child: SizedBox(
        width: 38,
        height: 34,
        child: Center(
          child: Text(
            label,
            style: CompilerText.sans(
              13,
              weight: FontWeight.w700,
              color: enabled ? context.ide.textPrimary : context.ide.textMuted,
            ),
          ),
        ),
      ),
    );

    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: context.ide.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.ide.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          step('A−', -1, fontSize > EditorSettings.minFontSize),
          SizedBox(
            width: 44,
            child: Text(
              '${fontSize.round()}px',
              textAlign: TextAlign.center,
              style: CompilerText.mono(12.5, color: context.ide.textPrimary, weight: FontWeight.w600),
            ),
          ),
          step('A+', 1, fontSize < EditorSettings.maxFontSize),
        ],
      ),
    );
  }
}

class _RunButton extends StatelessWidget {
  const _RunButton({required this.language, required this.isRunning, required this.onTap});

  final CompilerLanguage language;
  final bool isRunning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = isRunning ? 'Stop' : (language.isPreview ? 'Preview' : 'Run');
    final background = isRunning ? context.ide.surfaceRaised : context.ide.accent;
    final foreground = isRunning ? context.ide.error : context.ide.onAccent;

    return Tooltip(
      message: isRunning ? 'Stop execution' : (language.isPreview ? 'Render preview' : 'Run code (Ctrl + Enter)'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isRunning ? context.ide.error.withValues(alpha: 0.5) : context.ide.accent),
          boxShadow: isRunning
              ? const []
              : [
                  BoxShadow(
                    color: context.ide.accent.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: onTap,
            child: SizedBox(
              height: 42,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isRunning)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: context.ide.error),
                      )
                    else
                      Icon(
                        language.isPreview ? Icons.visibility_rounded : Icons.play_arrow_rounded,
                        size: 22,
                        color: foreground,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: CompilerText.sans(15, weight: FontWeight.w800, color: foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- pane tabs

class _PaneTabs extends StatelessWidget {
  const _PaneTabs({
    required this.panes,
    required this.selected,
    required this.language,
    required this.runState,
    required this.onSelect,
  });

  final List<_Pane> panes;
  final _Pane selected;
  final CompilerLanguage language;
  final RunState runState;
  final ValueChanged<_Pane> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.ide.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.ide.border),
        ),
        child: Row(children: [for (final pane in panes) Expanded(child: _tab(context, pane, pane == selected))]),
      ),
    );
  }

  Widget _tab(BuildContext context, _Pane pane, bool active) {
    final (IconData icon, String label) = switch (pane) {
      _Pane.code => (Icons.code_rounded, language.fileName),
      _Pane.input => (Icons.keyboard_alt_outlined, 'Input'),
      _Pane.output => (Icons.terminal_rounded, 'Output'),
      _Pane.preview => (Icons.web_rounded, 'Preview'),
    };

    Widget? indicator;
    if (pane == _Pane.output && !active) {
      final state = runState;
      if (state is RunInProgress) {
        indicator = const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1.6));
      } else if (state is RunCompleted || state is RunFailed) {
        final ok = state is RunCompleted && state.result.isSuccess;
        indicator = Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: ok ? context.ide.accent : context.ide.error, shape: BoxShape.circle),
        );
      }
    }

    final color = active ? context.ide.onAccent : context.ide.textSecondary;
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(pane),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: active ? context.ide.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pane == _Pane.code
                      ? CompilerText.mono(13, weight: FontWeight.w700, color: color)
                      : CompilerText.sans(13, weight: FontWeight.w700, color: color),
                ),
              ),
              if (indicator != null) ...[const SizedBox(width: 6), indicator],
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- editor panel

class _EditorPanel extends StatelessWidget {
  const _EditorPanel({
    required this.language,
    required this.controller,
    required this.focusNode,
    required this.undoController,
    required this.settings,
    required this.onCopy,
    required this.onReset,
    required this.onSettings,
    required this.onRunShortcut,
  });

  final CompilerLanguage language;
  final CodeEditingController controller;
  final FocusNode focusNode;
  final UndoHistoryController undoController;
  final EditorSettings settings;
  final VoidCallback onCopy;
  final VoidCallback onReset;
  final VoidCallback onSettings;
  final VoidCallback onRunShortcut;

  @override
  Widget build(BuildContext context) {
    return IdePanel(
      color: context.ide.editor,
      child: Column(
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.only(left: 12, right: 4),
            decoration: BoxDecoration(
              color: context.ide.surface,
              border: Border(bottom: BorderSide(color: context.ide.border)),
            ),
            child: Row(
              children: [
                Flexible(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: context.ide.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.ide.borderStrong),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LanguageBadge(language: language, size: 16),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              language.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CompilerText.mono(13, weight: FontWeight.w700, color: context.ide.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ValueListenableBuilder<UndoHistoryValue>(
                  valueListenable: undoController,
                  builder: (context, value, _) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IdeIconButton(
                        icon: Icons.undo_rounded,
                        tooltip: 'Undo',
                        onPressed: value.canUndo ? undoController.undo : null,
                      ),
                      IdeIconButton(
                        icon: Icons.redo_rounded,
                        tooltip: 'Redo',
                        onPressed: value.canRedo ? undoController.redo : null,
                      ),
                    ],
                  ),
                ),
                IdeIconButton(icon: Icons.copy_rounded, tooltip: 'Copy code', onPressed: onCopy),
                IdeIconButton(icon: Icons.restart_alt_rounded, tooltip: 'Reset code', onPressed: onReset),
              ],
            ),
          ),
          Expanded(
            child: CodeEditor(
              language: language,
              controller: controller,
              focusNode: focusNode,
              undoController: undoController,
              textStyle: CompilerText.mono(settings.fontSize, family: settings.fontFamily),
              onRunShortcut: onRunShortcut,
            ),
          ),
          _StatusBar(language: language, controller: controller, onSettings: onSettings),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.language, required this.controller, required this.onSettings});

  final CompilerLanguage language;
  final TextEditingController controller;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final style = CompilerText.mono(12, color: context.ide.textMuted);
    Widget divider() =>
        Container(width: 1, height: 12, margin: const EdgeInsets.symmetric(horizontal: 10), color: context.ide.border);

    // On phones the light/dark toggle lives here (bottom-left, as on the
    // web editor); wide layouts have it in the top bar.
    final showToggle = MediaQuery.sizeOf(context).width < 840;
    return Container(
      height: 38,
      padding: EdgeInsets.only(left: showToggle ? 4 : 14, right: 2),
      decoration: BoxDecoration(
        color: context.ide.surface,
        border: Border(top: BorderSide(color: context.ide.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            if (showToggle) ...[const CompilerThemeToggle(size: 30, compact: true), const SizedBox(width: 8)],
            Flexible(
              child: Text(language.runtime, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            if (constraints.maxWidth >= 380) ...[divider(), Text('UTF-8', style: style)],
            divider(),
            Flexible(
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final offset = value.selection.isValid ? value.selection.extentOffset.clamp(0, value.text.length) : 0;
                  final before = value.text.substring(0, offset);
                  final line = '\n'.allMatches(before).length + 1;
                  final col = offset - (before.lastIndexOf('\n') + 1) + 1;
                  return Text(
                    'Ln $line, Col $col',
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                  );
                },
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Editor settings',
              onPressed: onSettings,
              visualDensity: VisualDensity.compact,
              iconSize: 17,
              color: context.ide.textSecondary,
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
