import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:answare_calc/src/app.dart';

extension on WidgetTester {
  String get display => widget<Text>(find.byKey(const Key('display'))).data!;

  void mockClipboard({
    Future<String> Function()? read,
    ValueChanged<String>? write,
  }) {
    final messenger = binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData' && read != null) {
        return {'text': await read()};
      }
      if (call.method == 'Clipboard.setData') {
        write?.call((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  Future<void> shortcut(
    LogicalKeyboardKey modifier,
    LogicalKeyboardKey key,
  ) async {
    await sendKeyDownEvent(modifier);
    await sendKeyEvent(key);
    await sendKeyUpEvent(modifier);
    await pump();
  }

  Future<void> tapKey(String key) async {
    await tap(find.byKey(Key('btn-$key')));
    await pumpAndSettle();
  }

  Future<void> tapKeys(List<String> keys) async {
    for (final key in keys) {
      await tapKey(key);
    }
  }
}

void main() {
  for (final (operator, result) in [
    ('+', '10'),
    ('-', '6'),
    ('×', '16'),
    ('÷', '4'),
  ]) {
    testWidgets('keypad calculates 8 $operator 2', (tester) async {
      await tester.pumpWidget(const CalculatorApp());
      expect(tester.display, '0');
      await tester.tapKeys(['8', operator, '2', '=']);
      expect(tester.display, result);
    });
  }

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
      await tester.tapKeys(['6', '×']);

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
        '×',
        '-',
        '+',
        '+/-',
        '.',
        '=',
        ...'0123456789'.split(''),
      ]) {
        expect(find.byKey(Key('btn-$label')).hitTestable(), findsOneWidget);
      }
      await tester.tapKeys(['8', '=']);
      expect(tester.display, '48');
      final display = tester.getRect(find.byKey(const Key('display')));
      expect(display.height, greaterThan(0));
      expect(display.intersect(Offset.zero & size), display);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets(
    'equals previews a short answer and leaves the operand editable',
    (tester) async {
      await tester.pumpWidget(const CalculatorApp());
      await tester.tapKeys(['8', '×', '6']);
      expect(tester.display, '6');
      expect(find.text('= 48'), findsOneWidget);
      expect(find.bySemanticsLabel('Equals 48'), findsOneWidget);
      await tester.tapKeys(['0', '0', '0', '0']);
      expect(find.text('='), findsOneWidget);
      expect(find.bySemanticsLabel('Equals'), findsOneWidget);
      await tester.tapKey('=');
      expect(tester.display, '480000');
      expect(find.text('8 × 60000 ='), findsOneWidget);
      await tester.tapKey('2');
      expect(find.byKey(const Key('expression')), findsNothing);
    },
  );

  testWidgets('a new digit interrupts the reveal without a stale result', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['8', '×', '6']);
    await tester.tap(find.byKey(const Key('btn-=')));
    await tester.pump();
    final display = find.byKey(const Key('display'));
    final start = tester.widget<Text>(display).style!.color;
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.widget<Text>(display).style!.color, isNot(start));
    expect(tester.getSemantics(display).value, '48');
    await tester.sendKeyEvent(LogicalKeyboardKey.digit9);
    await tester.pump();
    expect(tester.display, '9');
    expect(find.text('48'), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.display, '9');
  });

  testWidgets('reduced motion shows previews, results and errors immediately', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['8', '×', '6']);
    expect(find.text('= 48'), findsOneWidget);
    final display = find.byKey(const Key('display'));
    for (final expected in ['48', 'Error']) {
      if (expected == 'Error') await tester.tapKeys(['÷', '0']);
      await tester.tap(find.byKey(const Key('btn-=')));
      await tester.pump();
      expect(tester.display, expected);
      final color = tester.widget<Text>(display).style!.color;
      final bounds = tester.getRect(display);
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.widget<Text>(display).style!.color, color);
      expect(tester.getRect(display), bounds);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('divide by zero', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['7', '÷', '0', '=']);
    expect(tester.display, 'Error');
    // recovery
    await tester.tapKey('9');
    expect(tester.display, '9');
  });

  testWidgets('backspace and sign toggle and percent', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['1', '2', '3', '⌫']);
    expect(tester.display, '12');
    await tester.tapKey('+/-');
    expect(tester.display, '-12');
    await tester.tapKey('+/-');
    expect(tester.display, '12');
    await tester.tapKey('%');
    expect(tester.display, '0.12');
  });

  testWidgets('clear entry then all clear', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['5', '+', '9', 'C']);
    expect(tester.display, '0');
    await tester.tapKeys(['8', '=']);
    expect(tester.display, '13'); // 5 + 8

    await tester.tapKey('AC');
    expect(tester.display, '0');
    expect(find.text('AC'), findsOneWidget);
  });

  testWidgets('Auto follows system brightness and overrides preserve input', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKey('9');

    void checkTheme(String label, Brightness iconBrightness) {
      expect(find.text(label), findsOneWidget);
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(region.value.statusBarIconBrightness, iconBrightness);
      expect(tester.display, '9');
    }

    Future<void> toggle() async {
      await tester.tap(find.byKey(const Key('theme-toggle')));
      await tester.pumpAndSettle();
    }

    checkTheme('Auto', Brightness.light);
    await toggle();
    checkTheme('Light', Brightness.dark);
    await toggle();
    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    checkTheme('Dark', Brightness.light);
    await toggle();
    checkTheme('Auto', Brightness.dark);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    checkTheme('Auto', Brightness.light);
  });

  testWidgets('Keyboard input works for desktop/web', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.equal,
    ); // '+' on US keyboards
    await tester.sendKeyUpEvent(LogicalKeyboardKey.equal);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(tester.display, '15');
  });

  testWidgets('modified shortcuts never fall through to digits or clear', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tapKeys(['7', '+', '4']);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.display, '11');

    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.pumpAndSettle();
    expect(tester.display, '0');
  });

  testWidgets('copy follows the display and never copies a preview or error', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    final copied = <String>[];
    tester.mockClipboard(write: copied.add);

    await tester.tapKeys(['8', '×', '6']);
    await tester.tap(find.byKey(const Key('copy-btn')));
    await tester.pump();
    expect(copied, ['6']);

    await tester.tapKey('=');
    await tester.shortcut(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC);
    expect(copied, ['6', '48']);

    await tester.tapKeys(['÷', '0', '=']);
    await tester.shortcut(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC);
    expect(tester.display, 'Error');
    expect(copied, ['6', '48']);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'clipboard shortcuts preserve an expression and reject invalid text',
    (tester) async {
      await tester.pumpWidget(const CalculatorApp());
      await tester.pump();
      var clipboard = '1,234.5';
      tester.mockClipboard(
        read: () async => clipboard,
        write: (text) => clipboard = text,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.numpad2);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadMultiply);
      await tester.shortcut(
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.keyV,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
      await tester.pump();
      await tester.shortcut(
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyC,
      );
      expect(clipboard, '2469');
      await tester.pump(const Duration(seconds: 3));
      clipboard = 'not a number';
      await tester.shortcut(
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyV,
      );
      expect(find.text('2469'), findsOneWidget);
      expect(find.text('Clipboard does not contain a number'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a delayed paste cannot overwrite a newer entry or undo clear', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.pump();
    final delayed = Completer<String>();
    tester.mockClipboard(read: () => delayed.future);
    await tester.tapKeys(['8', '+']);
    await tester.shortcut(
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.keyV,
    );
    await tester.tapKey('AC');
    await tester.tapKey('3');
    delayed.complete('42');
    await tester.pumpAndSettle();
    expect(tester.display, '3');
    expect(find.byKey(const Key('expression')), findsNothing);
  });

  testWidgets('the last paste wins even if the first read finishes later', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.pump();
    final first = Completer<String>();
    final second = Completer<String>();
    final reads = [first, second];
    tester.mockClipboard(read: () => reads.removeAt(0).future);
    await tester.shortcut(
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.keyV,
    );
    await tester.shortcut(
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.keyV,
    );
    second.complete('7');
    await tester.pumpAndSettle();
    expect(tester.display, '7');
    first.complete('2');
    await tester.pumpAndSettle();
    expect(tester.display, '7');
  });

  testWidgets('accessible labels describe actions and reflect clear state', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    expect(find.bySemanticsLabel('All clear'), findsOneWidget);
    expect(find.bySemanticsLabel('Copy result'), findsOneWidget);
    expect(find.bySemanticsLabel('Multiply'), findsOneWidget);
    await tester.tapKey('5');
    expect(find.bySemanticsLabel('Clear entry'), findsOneWidget);
    expect(tester.getSemantics(find.byKey(const Key('display'))).value, '5');
  });
}
