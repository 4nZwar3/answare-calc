import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:answare_calc/src/app.dart';

Future<void> tapBtn(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(Key('btn-$label')));
  // Settle FTappable press animations/timers.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

String displayText(WidgetTester tester) {
  final t = tester.widget<Text>(find.byKey(const Key('display')));
  return t.data!;
}

void main() {
  testWidgets('scientific notation preserves exponents ending in zero', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    for (final key in '1÷10000000000='.split('')) {
      await tapBtn(tester, key);
    }
    expect(displayText(tester), '1e-10');

    for (final key in '×10000000000='.split('')) {
      await tapBtn(tester, key);
    }
    expect(displayText(tester), '1');

    await tapBtn(tester, 'AC');
    for (final key in '10000000000×10000000000='.split('')) {
      await tapBtn(tester, key);
    }
    expect(double.parse(displayText(tester)), 1e20);
  });

  for (final (platform, size) in [
    (TargetPlatform.iOS, const Size(852, 393)),
    (TargetPlatform.android, const Size(731, 411)),
    (TargetPlatform.android, const Size(640, 320)),
    (TargetPlatform.macOS, const Size(400, 400)),
  ]) {
    testWidgets('$platform keeps display and keypad visible at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = size.flipped;
      await tester.pumpWidget(const CalculatorApp());
      await tapBtn(tester, '6');
      await tapBtn(tester, '×');

      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Theme toggle + copy + 20 keypad buttons.
      expect(
        find.byKey(const Key('theme-toggle')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byKey(const Key('copy-btn')).hitTestable(), findsOneWidget);
      for (final label in [
        'AC',
        '⌫',
        '%',
        '÷',
        '7',
        '8',
        '9',
        '×',
        '4',
        '5',
        '6',
        '-',
        '1',
        '2',
        '3',
        '+',
        '+/-',
        '0',
        '.',
        '=',
      ]) {
        expect(find.byKey(Key('btn-$label')).hitTestable(), findsOneWidget);
      }
      await tapBtn(tester, '8');
      await tapBtn(tester, '=');
      expect(displayText(tester), '48');
      final display = tester.getRect(find.byKey(const Key('display')));
      expect(display.height, greaterThan(0));
      expect(display.intersect(Offset.zero & size), display);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('basic operations', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    // 2+3=5
    await tapBtn(tester, '2');
    await tapBtn(tester, '+');
    await tapBtn(tester, '3');
    await tapBtn(tester, '=');
    expect(displayText(tester), '5');

    // clear
    await tapBtn(tester, 'AC');
    expect(displayText(tester), '0');

    // 7-4=3
    await tapBtn(tester, '7');
    await tapBtn(tester, '-');
    await tapBtn(tester, '4');
    await tapBtn(tester, '=');
    expect(displayText(tester), '3');

    // 6x8=48
    await tapBtn(tester, 'AC');
    await tapBtn(tester, '6');
    await tapBtn(tester, '×');
    await tapBtn(tester, '8');
    await tapBtn(tester, '=');
    expect(displayText(tester), '48');

    // 9/3=3
    await tapBtn(tester, 'AC');
    await tapBtn(tester, '9');
    await tapBtn(tester, '÷');
    await tapBtn(tester, '3');
    await tapBtn(tester, '=');
    expect(displayText(tester), '3');
  });

  testWidgets('decimal and leading zero', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '.');
    await tapBtn(tester, '5');
    await tapBtn(tester, '+');
    await tapBtn(tester, '0');
    await tapBtn(tester, '.');
    await tapBtn(tester, '5');
    await tapBtn(tester, '=');
    expect(displayText(tester), '1');
  });

  testWidgets('chained operations', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '2');
    await tapBtn(tester, '+');
    await tapBtn(tester, '3');
    await tapBtn(tester, '+'); // should compute 2+3 then wait for next
    expect(displayText(tester), '5');
    await tapBtn(tester, '4');
    await tapBtn(tester, '=');
    expect(displayText(tester), '9');
  });

  testWidgets('divide by zero', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '7');
    await tapBtn(tester, '÷');
    await tapBtn(tester, '0');
    await tapBtn(tester, '=');
    expect(displayText(tester), 'Error');
    // recovery
    await tapBtn(tester, '9');
    expect(displayText(tester), '9');
  });

  testWidgets('backspace and sign toggle and percent', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '1');
    await tapBtn(tester, '2');
    await tapBtn(tester, '3');
    await tapBtn(tester, '⌫');
    expect(displayText(tester), '12');
    await tapBtn(tester, '+/-');
    expect(displayText(tester), '-12');
    await tapBtn(tester, '+/-');
    expect(displayText(tester), '12');
    await tapBtn(tester, '%');
    expect(displayText(tester), '0.12');
  });

  testWidgets('clear entry then all clear', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '5');
    await tapBtn(tester, '+');
    await tapBtn(tester, '9');
    await tapBtn(tester, 'C'); // clears current entry
    expect(displayText(tester), '0');
    await tapBtn(tester, '8');
    await tapBtn(tester, '=');
    expect(displayText(tester), '13'); // 5 + 8

    await tapBtn(tester, 'AC'); // now all clear
    expect(displayText(tester), '0');
    expect(find.text('AC'), findsOneWidget);
  });

  testWidgets('repeated equals keeps the previous result', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '5');
    await tapBtn(tester, '+');
    await tapBtn(tester, '2');
    await tapBtn(tester, '=');
    expect(displayText(tester), '7');
    await tapBtn(tester, '=');
    expect(displayText(tester), '7');
  });

  testWidgets('operator after equals starts new calculation', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tapBtn(tester, '5');
    await tapBtn(tester, '+');
    await tapBtn(tester, '2');
    await tapBtn(tester, '=');
    expect(displayText(tester), '7');
    await tapBtn(tester, '×');
    await tapBtn(tester, '3');
    await tapBtn(tester, '=');
    expect(displayText(tester), '21');
  });
}
