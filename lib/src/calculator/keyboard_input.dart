import 'package:flutter/services.dart';

/// Maps printable and numpad input to the same actions as the keypad.
String? calculatorKey(KeyEvent event) {
  final key = event.logicalKey;
  final char = event.character;
  final shifted = HardwareKeyboard.instance.isShiftPressed;
  if (shifted && key == LogicalKeyboardKey.equal) return '+';
  if (shifted && key == LogicalKeyboardKey.digit5) return '%';
  if (shifted && key == LogicalKeyboardKey.digit8) return '×';
  if (char != null && RegExp(r'^[0-9]$').hasMatch(char)) return char;
  switch (char) {
    case 'x' || 'X' || '*' || '×':
      return '×';
    case '/' || '÷':
      return '÷';
    case ',' || '.':
      return '.';
    case '+' || '-' || '=' || '%':
      return char;
    case 'c' || 'C':
      return 'AC';
  }

  // Some platforms only supply logical keys, particularly on the numpad.
  for (final zero in [LogicalKeyboardKey.digit0, LogicalKeyboardKey.numpad0]) {
    final digit = key.keyId - zero.keyId;
    if (digit >= 0 && digit <= 9) return digit.toString();
  }
  return switch (key) {
    LogicalKeyboardKey.enter ||
    LogicalKeyboardKey.numpadEnter ||
    LogicalKeyboardKey.equal ||
    LogicalKeyboardKey.numpadEqual => '=',
    LogicalKeyboardKey.backspace || LogicalKeyboardKey.delete => '⌫',
    LogicalKeyboardKey.escape || LogicalKeyboardKey.keyC => 'AC',
    LogicalKeyboardKey.add || LogicalKeyboardKey.numpadAdd => '+',
    LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract => '-',
    LogicalKeyboardKey.keyX ||
    LogicalKeyboardKey.asterisk ||
    LogicalKeyboardKey.numpadMultiply => '×',
    LogicalKeyboardKey.slash || LogicalKeyboardKey.numpadDivide => '÷',
    LogicalKeyboardKey.numpadDecimal ||
    LogicalKeyboardKey.period ||
    LogicalKeyboardKey.comma => '.',
    _ => null,
  };
}
