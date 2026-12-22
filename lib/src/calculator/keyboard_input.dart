import 'package:flutter/services.dart';

import 'calculator_key.dart';

/// Maps printable and numpad input to the same actions as the keypad.
CalculatorKey? calculatorKey(KeyEvent event) {
  final key = event.logicalKey;
  final char = event.character;
  final shifted = HardwareKeyboard.instance.isShiftPressed;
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
