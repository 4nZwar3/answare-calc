// A typed entry preserves text such as "2.00". Completed values keep their
// full precision, even when the display rounds them to fit.
class _Entry {
  _Entry.typed(String text) : input = text, value = double.parse(text);
  _Entry.result(this.value) : input = null;

  final String? input;
  final double value;

  String get display => input ?? _formatResult(value);

  _Entry negate() {
    final text = input;
    if (text == null) return _Entry.result(-value);
    return _Entry.typed(text.startsWith('-') ? text.substring(1) : '-$text');
  }
}

class CalculatorEngine {
  _Entry _entry = _Entry.typed('0');
  ({double left, String op})? _pending;

  // While waiting, another operator replaces the pending one. A pasted
  // number or percentage counts as an operand even though it isn't editable.
  bool _waiting = false;
  String? get _input => _waiting ? null : _entry.input;

  String get display => _entry.display;
  String? get operator => _pending?.op;
  bool get hasError => !_entry.value.isFinite;
  String get expression => switch (_pending) {
    null => '',
    (left: final left, op: final op) => '${_formatResult(left)} $op',
  };

  String get clearLabel => _input == null || _input == '0' ? 'AC' : 'C';

  void press(String key) {
    switch (key) {
      case 'AC':
        _clear();
      case 'C':
        _type('0');
      case '⌫':
        _backspace();
      case '+/-':
        if (!hasError && display != '0') _entry = _entry.negate();
      case '%':
        if (!hasError) setValue(_entry.value / 100);
      case '.':
        final text = _input ?? '0';
        if (!text.contains('.')) _type('$text.');
      case '=':
        _equals();
      case '+' || '-' || '×' || '÷':
        _inputOperator(key);
      default:
        _inputDigit(key);
    }
  }

  void _type(String input) {
    _entry = _Entry.typed(input);
    _waiting = false;
  }

  void _inputDigit(String digit) {
    assert(RegExp(r'^[0-9]$').hasMatch(digit));
    final text = _input;
    if (text == null || text == '0') {
      _type(digit);
    } else if (RegExp(r'[0-9]').allMatches(text).length < 16) {
      _type('$text$digit');
    }
  }

  void _inputOperator(String op) {
    if (hasError) _clear();
    if (!_waiting) _equals();
    if (hasError) return;
    _pending = (left: _entry.value, op: op);
    _waiting = true;
  }

  void _backspace() {
    final text = _input ?? '';
    if (text.length <= 1 || (text.length == 2 && text.startsWith('-'))) {
      _type('0');
    } else {
      _type(text.substring(0, text.length - 1));
    }
  }

  void _clear() {
    _pending = null;
    _type('0');
  }

  void _equals() {
    final pending = _pending;
    if (pending == null) return;
    final a = pending.left;
    final b = _entry.value;
    _pending = null;
    setValue(switch (pending.op) {
      '+' => a + b,
      '-' => a - b,
      '×' => a * b,
      '÷' => a / b,
      _ => throw StateError('Unknown operator ${pending.op}'),
    });
  }

  /// A pasted number or percentage can be the right side of an operation.
  void setValue(double value) {
    if (!value.isFinite) _pending = null;
    _entry = _Entry.result(value);
    _waiting = false;
  }
}

String _formatResult(double value) {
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
