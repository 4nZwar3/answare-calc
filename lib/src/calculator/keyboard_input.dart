import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'calculator_key.dart';

/// Only consume supported shortcuts. In particular, Ctrl/Cmd+C must never
/// fall through to the calculator's unmodified C (all clear).
KeyEventResult handleCalculatorKey(
  KeyEvent event, {
  required ValueChanged<CalculatorKey> onPress,
  required VoidCallback onCopy,
  required VoidCallback onPaste,
}) {
  final keyboard = HardwareKeyboard.instance;
  if (event is KeyUpEvent || keyboard.isAltPressed) {
    return KeyEventResult.ignored;
  }

  if (keyboard.isMetaPressed || keyboard.isControlPressed) {
    if (event is! KeyDownEvent || keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyC:
        onCopy();
      case LogicalKeyboardKey.keyV:
        onPaste();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  final key = _calculatorKey(event, keyboard.isShiftPressed);
  if (key == null) return KeyEventResult.ignored;
  onPress(key);
  return KeyEventResult.handled;
}

CalculatorKey? _calculatorKey(KeyEvent event, bool shifted) {
  final key = event.logicalKey;
  final char = event.character;
  if (shifted && key == LogicalKeyboardKey.equal) return Operation.add;
  if (shifted && key == LogicalKeyboardKey.digit5) return Command.percent;
  if (shifted && key == LogicalKeyboardKey.digit8) return Operation.multiply;
  if (char != null) {
    final CalculatorKey? input = switch (char) {
      'x' || 'X' || '*' => Operation.multiply,
      '/' => Operation.divide,
      ',' => Command.decimal,
      'c' || 'C' => Command.clearAll,
      _ => CalculatorKey.fromSymbol(char),
    };
    if (input != null) return input;
  }

  // Some platforms only supply logical keys, particularly on the numpad.
  for (final zero in [LogicalKeyboardKey.digit0, LogicalKeyboardKey.numpad0]) {
    final digit = key.keyId - zero.keyId;
    if (digit >= 0 && digit <= 9) return Digit.values[digit];
  }
  return switch (key) {
    LogicalKeyboardKey.enter ||
    LogicalKeyboardKey.numpadEnter ||
    LogicalKeyboardKey.equal ||
    LogicalKeyboardKey.numpadEqual => Command.equals,
    LogicalKeyboardKey.backspace ||
    LogicalKeyboardKey.delete => Command.backspace,
    LogicalKeyboardKey.escape || LogicalKeyboardKey.keyC => Command.clearAll,
    LogicalKeyboardKey.add || LogicalKeyboardKey.numpadAdd => Operation.add,
    LogicalKeyboardKey.minus ||
    LogicalKeyboardKey.numpadSubtract => Operation.subtract,
    LogicalKeyboardKey.keyX ||
    LogicalKeyboardKey.asterisk ||
    LogicalKeyboardKey.numpadMultiply => Operation.multiply,
    LogicalKeyboardKey.slash ||
    LogicalKeyboardKey.numpadDivide => Operation.divide,
    LogicalKeyboardKey.numpadDecimal ||
    LogicalKeyboardKey.period ||
    LogicalKeyboardKey.comma => Command.decimal,
    _ => null,
  };
}
