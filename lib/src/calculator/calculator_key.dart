/// The keypad and hardware keyboard both produce these inputs.
sealed class CalculatorKey {
  String get symbol;

  static final _symbols = {
    for (final key in <CalculatorKey>[
      ...Digit.values,
      ...Operation.values,
      ...Command.values,
    ])
      key.symbol: key,
  };

  static CalculatorKey? fromSymbol(String symbol) => _symbols[symbol];
}

enum Digit implements CalculatorKey {
  zero,
  one,
  two,
  three,
  four,
  five,
  six,
  seven,
  eight,
  nine;

  @override
  String get symbol => index.toString();
}

enum Operation implements CalculatorKey {
  add('+'),
  subtract('-'),
  multiply('×'),
  divide('÷');

  const Operation(this.symbol);

  @override
  final String symbol;

  double apply(double left, double right) => switch (this) {
    add => left + right,
    subtract => left - right,
    multiply => left * right,
    divide => left / right,
  };
}

enum Command implements CalculatorKey {
  clearAll('AC'),
  clearEntry('C'),
  backspace('⌫'),
  percent('%'),
  toggleSign('+/-'),
  decimal('.'),
  equals('=');

  const Command(this.symbol);

  @override
  final String symbol;
}
