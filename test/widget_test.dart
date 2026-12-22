import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:answare_calc/src/app.dart';

void main() {
  testWidgets('Calculator performs basic addition', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Initial display shows 0.
    expect(find.byKey(const Key('display')), findsOneWidget);

    Future<void> tap(String k) async {
      await tester.tap(find.byKey(Key(k)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    await tap('btn-2');
    await tap('btn-+');
    await tap('btn-3');
    await tap('btn-=');

    // Result should be 5.
    final display = tester.widget<Text>(find.byKey(const Key('display')));
    expect(display.data, '5');
  });

  testWidgets('Auto follows system brightness and overrides preserve input', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const CalculatorApp());
    await tester.tap(find.byKey(const Key('btn-9')));
    await tester.pumpAndSettle();

    void checkTheme(String label, Brightness iconBrightness) {
      expect(find.text(label), findsOneWidget);
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(region.value.statusBarIconBrightness, iconBrightness);
      expect(tester.widget<Text>(find.byKey(const Key('display'))).data, '9');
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

    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.equal,
    ); // '+' on US keyboards
    await tester.sendKeyUpEvent(LogicalKeyboardKey.equal);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    final display = tester.widget<Text>(find.byKey(const Key('display')));
    expect(display.data, '15');
  });

  testWidgets('Copy button copies current result', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    Future<void> tap(String k) async {
      await tester.tap(find.byKey(Key(k)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tap('btn-9');
    await tap('btn-=');
    await tester.tap(find.byKey(const Key('copy-btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(copied, '9');
  });

  testWidgets(
    'clipboard shortcuts preserve an expression and reject invalid text',
    (tester) async {
      await tester.pumpWidget(const CalculatorApp());
      await tester.pump();
      var clipboard = '1,234.5';
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') return {'text': clipboard};
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      Future<void> shortcut(
        LogicalKeyboardKey modifier,
        LogicalKeyboardKey key,
      ) async {
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyEvent(key);
        await tester.sendKeyUpEvent(modifier);
        await tester.pump();
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.numpad2);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadMultiply);
      await shortcut(LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.keyV);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
      await tester.pump();
      await shortcut(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyC);
      expect(clipboard, '2469');
      await tester.pump(const Duration(seconds: 3));
      clipboard = 'not a number';
      await shortcut(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyV);
      expect(find.text('2469'), findsOneWidget);
      expect(find.text('Clipboard does not contain a number'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('accessible labels describe actions and reflect clear state', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    expect(find.bySemanticsLabel('All clear'), findsOneWidget);
    expect(find.bySemanticsLabel('Copy result'), findsOneWidget);
    expect(find.bySemanticsLabel('Multiply'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn-5')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Clear entry'), findsOneWidget);
    expect(tester.getSemantics(find.byKey(const Key('display'))).value, '5');
  });
}
