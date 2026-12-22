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

  // A clipboard read may outlive a keystroke, a clear, or another paste.
  // Only the most recent input may change the calculation.
  int _inputRevision = 0;

  void _press(CalculatorKey key) {
    _inputRevision++;
    setState(() => _engine.press(key));
  }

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
    final text = _engine.readout.copyText;
    if (text == null) return;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _notify('Copied to clipboard');
    } on PlatformException {
      _notify('Could not copy the result');
    }
  }

  Future<void> _paste() async {
    final revision = ++_inputRevision;
    try {
      final value = await pasteNumber();
      if (!mounted || revision != _inputRevision) return;
      if (value == null) {
        _notify('Clipboard does not contain a number');
      } else {
        setState(() => _engine.setValue(value));
      }
    } on PlatformException {
      if (revision == _inputRevision) _notify('Could not read the clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final readout = _engine.readout;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) => handleCalculatorKey(
        event,
        onPress: _press,
        onCopy: _copy,
        onPaste: _paste,
      ),
      child: CalculatorLayout(
        header: CalculatorHeader(
          mode: widget.themeMode,
          onToggle: () => widget.onThemeModeChanged(widget.themeMode.next()),
          onCopy: readout.copyText == null ? null : _copy,
        ),
        display: CalculatorDisplay(readout: readout),
        keypad: CalculatorKeypad(
          clearKey: _engine.clearKey,
          activeOperator: _engine.activeOperator,
          preview: _engine.preview,
          onPress: _tap,
        ),
      ),
    );
  }
}
