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

enum ReadoutKind { input, result, error }

/// The value, its context and its meaning at a single point in time.
/// Copy always uses the number shown, never a preview or an error message.
class Readout {
  const Readout._(this.kind, this.value, this.expression);

  final ReadoutKind kind;
  final String value;
  final String expression;

  String? get copyText => kind == ReadoutKind.error ? null : value;
}

/// Evaluates operations from left to right. Pressing another operator before
/// entering an operand replaces the operator. Equals reuses the left operand
/// if the right operand is missing, and does nothing after a completed result.
class CalculatorEngine {
  _Entry _entry = _Entry.zero;
  ({double left, Operation op})? _pending;

  // While waiting, another operator replaces the pending one. A pasted
  // number or percentage counts as an operand even though it isn't editable.
  bool _waiting = false;
  _Entry get _editable => _waiting ? _Entry.zero : _entry;

  Operation? get activeOperator => _pending?.op;
  bool get _hasError => !_entry.value.isFinite;

  Readout get readout {
    if (_hasError) return const Readout._(ReadoutKind.error, 'Error', '');
    final pending = _pending;
    if (pending != null) {
      final expression = '${_formatResult(pending.left)} ${pending.op.symbol}';
      return Readout._(ReadoutKind.input, _entry.display, expression);
    }
    final calculation = _entry.calculation;
    return calculation == null
        ? Readout._(ReadoutKind.input, _entry.display, '')
        : Readout._(ReadoutKind.result, _entry.display, calculation);
  }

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
        if (!_hasError) setValue(_entry.value / 100);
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
    if (_hasError) _clear();
    if (!_waiting) _equals();
    if (_hasError) return;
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
    final before = readout;
    final calculation = answer.isFinite
        ? '${before.expression} ${before.value} ='
        : null;
    _pending = null;
    _enter(_Entry.result(answer, calculation: calculation));
  }

  /// A pasted number or percentage can be the right side of an operation.
  void setValue(double value) => _enter(_Entry.result(value));
}

String _formatResult(double value) {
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
