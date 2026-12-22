// Waiting for an operand and showing a completed value both replace the
// display on the next digit, but only the latter participates in chaining.
enum _Entry { typing, waiting, result }

class CalculatorEngine {
  String _display = '0';
  double? _firstOperand;
  String? _operator;
  _Entry _entry = _Entry.typing;

  String get display => _display;
  String? get operator => _operator;
  bool get hasError => _display == 'Error';
  String get expression =>
      _operator == null ? '' : '${formatResult(_firstOperand!)} $_operator';

  bool get canClearEntry => _entry == _Entry.typing && _display != '0';
  String get clearLabel => canClearEntry ? 'C' : 'AC';

  void press(String key) {
    switch (key) {
      case 'AC':
        clear();
      case 'C':
        clearEntry();
      case '⌫':
        backspace();
      case '+/-':
        toggleSign();
      case '%':
        percent();
      case '.':
        inputDecimal();
      case '=':
        equals();
      case '+' || '-' || '×' || '÷':
        inputOperator(key);
      default:
        inputDigit(key);
    }
  }

  void inputDigit(String digit) {
    assert(RegExp(r'^[0-9]$').hasMatch(digit));
    if (_entry != _Entry.typing || _display == '0') {
      _display = digit;
      _entry = _Entry.typing;
    } else if (_display.replaceAll(RegExp(r'[^0-9]'), '').length < 16) {
      _display += digit;
    }
  }

  void inputDecimal() {
    if (_entry != _Entry.typing) clearEntry();
    if (!_display.contains('.')) _display += '.';
  }

  void inputOperator(String op) {
    if (hasError) clear();
    if (_operator != null && _entry != _Entry.waiting) {
      equals();
      if (hasError) return;
    }
    _firstOperand = double.parse(_display);
    _operator = op;
    _entry = _Entry.waiting;
  }

  void toggleSign() {
    if (_display == '0' || hasError) return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void percent() {
    if (!hasError) setValue(double.parse(_display) / 100);
  }

  void backspace() {
    if (_entry != _Entry.typing ||
        _display.length == 1 ||
        (_display.length == 2 && _display.startsWith('-'))) {
      clearEntry();
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
  }

  void clear() {
    _firstOperand = null;
    _operator = null;
    clearEntry();
  }

  void clearEntry() {
    _display = '0';
    _entry = _Entry.typing;
  }

  void equals() {
    if (_operator == null) return;
    final a = _firstOperand!;
    final b = double.parse(_display);
    final result = switch (_operator) {
      '+' => a + b,
      '-' => a - b,
      '×' => a * b,
      '÷' => a / b,
      _ => throw StateError('Unknown operator $_operator'),
    };
    _operator = null;
    _firstOperand = null;
    setValue(result);
  }

  /// A pasted number or percentage can be the right side of an operation.
  void setValue(double value) {
    if (!value.isFinite) clear();
    _display = formatResult(value);
    _entry = _Entry.result;
  }

  static String formatResult(double value) {
    if (!value.isFinite) return 'Error';
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    final parts = value.toStringAsPrecision(12).split('e');
    // Trim the fractional part without touching zeros in the exponent.
    if (parts.first.contains('.')) {
      parts[0] = parts.first.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return parts.join('e');
  }
}
