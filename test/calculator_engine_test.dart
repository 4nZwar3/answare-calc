import 'package:answare_calc/src/calculator/calculator_clipboard.dart';
import 'package:answare_calc/src/calculator/calculator_engine.dart';
import 'package:answare_calc/src/calculator/calculator_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculatorEngine engine;
  setUp(() => engine = CalculatorEngine());

  void enter(String sequence) {
    for (final symbol in sequence.split('')) {
      engine.press(CalculatorKey.fromSymbol(symbol)!);
    }
  }

  test('C clears just the entry and AC cancels the pending operation', () {
    expect(engine.clearKey, Command.clearAll);
    enter('8+3');
    expect(engine.clearKey, Command.clearEntry);
    engine.press(Command.clearEntry);
    expect(engine.expression, '8 +');
    expect(engine.clearKey, Command.clearAll);
    engine.press(Command.clearAll);
    expect(engine.expression, isEmpty);
    enter('2=');
    expect(engine.display, '2');
  });

  test('scientific notation preserves exponents ending in zero', () {
    enter('1÷10000000000=');
    expect(engine.display, '1e-10');
    enter('×10000000000=');
    expect(engine.display, '1');
    enter('10000000000×10000000000=');
    expect(double.parse(engine.display), 1e20);
  });

  test('decimal point starts a new entry with a leading zero', () {
    enter('.5+0.5=');
    expect(engine.display, '1');
  });

  test(
    'editing a negative fraction preserves its sign without extra zeros',
    () {
      enter('8+.5');
      engine.press(Command.toggleSign);
      enter('⌫⌫');
      expect(engine.display, '-0');
      enter('03');
      expect(engine.display, '-3');
      expect(engine.preview, '5');
      enter('⌫');
      expect(engine.display, '0');
      expect(engine.expression, '8 +');
    },
  );

  test('typing preserves decimal zeros until a result replaces the entry', () {
    enter('2.00');
    engine.press(Command.toggleSign);
    expect(engine.display, '-2.00');
    enter('×3.00=');
    expect(engine.display, '-6');
    enter('.4');
    expect(engine.display, '0.4');
    engine.setValue(25);
    enter('⌫');
    expect(engine.display, '0');
  });

  test('a chained operator evaluates the pending operation immediately', () {
    enter('2+3+');
    expect(engine.display, '5');
    enter('4=');
    expect(engine.display, '9');
  });

  test('equals leaves a result ready for another operator', () {
    enter('5+2=');
    expect(engine.display, '7');
    enter('=');
    expect(engine.display, '7');
    enter('×3=');
    expect(engine.display, '21');
  });

  test('operator replacement and immediate chaining', () {
    enter('6+×3-2=');
    expect(engine.display, '16');
  });

  test('preview follows the right operand without committing it', () {
    enter('8×');
    expect(engine.preview, isNull);
    enter('6');
    expect(engine.preview, '48');
    expect(engine.display, '6');
    enter('0');
    expect(engine.preview, '480');
    enter('=');
    expect(engine.preview, isNull);
    expect(engine.expression, '8 × 60 =');
    enter('=');
    expect(engine.expression, '8 × 60 =');
    enter('4');
    expect(engine.expression, isEmpty);
  });

  test('preview skips division by zero and handles pasted values', () {
    enter('6÷0.');
    expect(engine.preview, isNull);
    expect(engine.hasError, isFalse);
    enter('5');
    expect(engine.preview, '12');
    engine.setValue(-2);
    expect(engine.preview, '-3');
    enter('=');
    expect(engine.display, '-3');
    expect(engine.expression, '6 ÷ -2 =');
    engine.press(Command.clearAll);
    expect(engine.expression, isEmpty);
  });

  test('display rounding does not change the next calculation', () {
    enter('1÷3×3=');
    expect(engine.display, '1');
    enter('1÷3=');
    expect(engine.display, '0.333333333333');
    engine.press(Command.toggleSign);
    enter('×3=');
    expect(engine.display, '-1');
  });

  test('pasted operands keep their precision through equals', () {
    enter('3×');
    engine.setValue(1 / 3);
    enter('=');
    expect(engine.display, '1');
  });

  test('chaining uses the percentage as a completed operand', () {
    enter('8×50%+1=');
    expect(engine.display, '5');
  });

  test('a pasted value can complete a calculation or start a new one', () {
    enter('6×');
    engine.setValue(-2.5);
    expect(engine.expression, '6 ×');
    enter('+5=');
    expect(engine.display, '-10');
    engine.setValue(42);
    enter('3');
    expect(engine.display, '3');
  });

  test('chained division by zero drops the pending operation', () {
    enter('8÷0+');
    expect(engine.hasError, isTrue);
    expect(engine.expression, isEmpty);
    enter('.5+1=');
    expect(engine.display, '1.5');
  });

  test('input is limited to 16 digits and a single decimal point', () {
    enter('12..34567890123456789');
    expect(engine.display, '12.34567890123456');
  });

  test('clipboard accepts grouped, signed and exponential values', () {
    expect(parseClipboardNumber(' −1,234.5 '), -1234.5);
    expect(parseClipboardNumber('12\u202f345'), 12345);
    expect(parseClipboardNumber('1e-10'), 1e-10);
    for (final text in [
      '1,2',
      '1 2',
      '1 + 2',
      '',
      'NaN',
      'Infinity',
      '1e500',
    ]) {
      expect(parseClipboardNumber(text), isNull, reason: text);
    }
  });
}
