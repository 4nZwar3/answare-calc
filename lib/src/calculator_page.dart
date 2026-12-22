import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'calculator/calculator_clipboard.dart';
import 'calculator/calculator_engine.dart';
import 'calculator/calculator_key.dart';
import 'calculator/keyboard_input.dart';
import 'theme/app_theme_mode.dart';
import 'widgets/calculator_display.dart';
import 'widgets/calculator_header.dart';
import 'widgets/calculator_keypad.dart';
import 'widgets/calculator_layout.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final _engine = CalculatorEngine();

  void _press(CalculatorKey key) => setState(() => _engine.press(key));

  void _tap(CalculatorKey key) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android) {
      HapticFeedback.lightImpact();
    }
    _press(key);
  }

  void _notify(String message) {
    if (!mounted) return;
    showFToast(
      context: context,
      title: Text(message),
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _copy() async {
    if (_engine.hasError) return;
    try {
      await Clipboard.setData(ClipboardData(text: _engine.display));
      _notify('Copied to clipboard');
    } on PlatformException {
      _notify('Could not copy the result');
    }
  }

  Future<void> _paste() async {
    try {
      final value = await pasteNumber();
      if (!mounted) return;
      if (value == null) {
        _notify('Clipboard does not contain a number');
      } else {
        setState(() => _engine.setValue(value));
      }
    } on PlatformException {
      _notify('Could not read the clipboard');
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isAltPressed) return KeyEventResult.ignored;
    if (keyboard.isMetaPressed || keyboard.isControlPressed) {
      if (event is! KeyDownEvent || keyboard.isShiftPressed) {
        return KeyEventResult.ignored;
      }
      switch (event.logicalKey) {
        case LogicalKeyboardKey.keyC:
          _copy();
        case LogicalKeyboardKey.keyV:
          _paste();
        default:
          return KeyEventResult.ignored;
      }
    } else {
      final key = calculatorKey(event);
      if (key == null) return KeyEventResult.ignored;
      _press(key);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: CalculatorLayout(
        header: CalculatorHeader(
          mode: widget.themeMode,
          onToggle: () => widget.onThemeModeChanged(widget.themeMode.next()),
          onCopy: _engine.hasError ? null : _copy,
        ),
        display: CalculatorDisplay(
          expression: _engine.expression,
          value: _engine.display,
          hasError: _engine.hasError,
        ),
        keypad: CalculatorKeypad(
          clearKey: _engine.clearKey,
          activeOperator: _engine.activeOperator,
          onPress: _tap,
        ),
      ),
    );
  }
}
