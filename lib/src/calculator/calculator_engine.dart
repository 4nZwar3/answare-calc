import 'calculator_key.dart';

/// A typed number preserves unfinished input such as "-0." and "2.00".
/// Computed or pasted values keep full precision and start fresh on the
/// next digit, decimal point or backspace.
class _Entry {
  static final zero = _Entry._typed('0');
  static const _maxDigits = 16;

  _Entry._typed(String text)
    : _input = text,
      value = double.parse(text),
      calculation = null;
  _Entry.result(this.value, {this.calculation}) : _input = null;

  final String? _input;
  final double value;
  final String? calculation;

  String get display => _input ?? _formatResult(value);
  bool get canClear => _input != null && _input != '0';

  _Entry append(Digit digit) {
    final text = _input;
    if (text == null || text == '0') return _Entry._typed(digit.symbol);
    if (text == '-0') return _Entry._typed('-${digit.symbol}');
    if (RegExp(r'[0-9]').allMatches(text).length >= _maxDigits) return this;
    return _Entry._typed('$text${digit.symbol}');
  }

  _Entry decimal() {
    final text = _input ?? '0';
    return text.contains('.') ? this : _Entry._typed('$text.');
  }

  _Entry backspace() {
    final text = _input;
    if (text == null || text.length == 1) return zero;
    final prefix = text.substring(0, text.length - 1);
    return prefix == '-' ? zero : _Entry._typed(prefix);
  }

  _Entry negate() {
    final text = _input;
    if (text == null) {
      return value.isFinite && value != 0 ? _Entry.result(-value) : this;
    }
    if (text == '0') return this;
    return _Entry._typed(text.startsWith('-') ? text.substring(1) : '-$text');
  }
}

class CalculatorEngine {
  _Entry _entry = _Entry.zero;
  ({double left, Operation op})? _pending;

  // While waiting, another operator replaces the pending one. A pasted
  // number or percentage counts as an operand even though it isn't editable.
  bool _waiting = false;
  _Entry get _editable => _waiting ? _Entry.zero : _entry;

  String get display => _entry.display;
  Operation? get activeOperator => _pending?.op;
  bool get isResult => _pending == null && _entry.calculation != null;
  bool get hasError => !_entry.value.isFinite;
  String get expression => switch (_pending) {
    null => _entry.calculation ?? '',
    (left: final left, op: final op) => '${_formatResult(left)} ${op.symbol}',
  };

  double? get _answer => switch (_pending) {
    null => null,
    (left: final left, op: final op) => op.apply(left, _entry.value),
  };

  /// Preview only an entered operand. An incomplete divisor such as "0."
  /// should never show an error or change the calculation.
  String? get preview {
    if (_waiting) return null;
    final answer = _answer;
    return answer != null && answer.isFinite ? _formatResult(answer) : null;
  }

  Command get clearKey =>
      _editable.canClear ? Command.clearEntry : Command.clearAll;

  void press(CalculatorKey key) {
    switch (key) {
      case Command.clearAll:
        _clear();
      case Command.clearEntry:
        _enter(_Entry.zero);
      case Command.backspace:
        _enter(_editable.backspace());
      case Command.toggleSign:
        _entry = _entry.negate();
      case Command.percent:
        if (!hasError) setValue(_entry.value / 100);
      case Command.decimal:
        _enter(_editable.decimal());
      case Command.equals:
        _equals();
      case Operation():
        _inputOperator(key);
      case Digit():
        _enter(_editable.append(key));
    }
  }

  void _enter(_Entry entry) {
    if (!entry.value.isFinite) _pending = null;
    _entry = entry;
    _waiting = false;
  }

  void _inputOperator(Operation op) {
    if (hasError) _clear();
    if (!_waiting) _equals();
    if (hasError) return;
    _pending = (left: _entry.value, op: op);
    _waiting = true;
  }

  void _clear() {
    _pending = null;
    _enter(_Entry.zero);
  }

  void _equals() {
    final answer = _answer;
    if (answer == null) return;
    final calculation = answer.isFinite ? '$expression $display =' : null;
    _pending = null;
    _enter(_Entry.result(answer, calculation: calculation));
  }

  /// A pasted number or percentage can be the right side of an operation.
  void setValue(double value) => _enter(_Entry.result(value));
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
