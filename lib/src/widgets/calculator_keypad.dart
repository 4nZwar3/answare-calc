import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../calculator/calculator_key.dart';
import '../theme/calculator_colors.dart';

class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({
    super.key,
    required this.onPress,
    required this.clearKey,
    required this.activeOperator,
    required this.preview,
  });

  final ValueChanged<CalculatorKey> onPress;
  final Command clearKey;
  final Operation? activeOperator;
  final String? preview;

  @override
  Widget build(BuildContext context) {
    // Keep the equals key legible. Never round or truncate a long preview.
    final answer = preview;
    final shortAnswer = answer != null && answer.length <= 5 ? answer : null;
    final rows = <List<CalculatorKey>>[
      [clearKey, Command.backspace, Command.percent, Operation.divide],
      const [Digit.seven, Digit.eight, Digit.nine, Operation.multiply],
      const [Digit.four, Digit.five, Digit.six, Operation.subtract],
      const [Digit.one, Digit.two, Digit.three, Operation.add],
      const [Command.toggleSign, Digit.zero, Command.decimal, Command.equals],
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      child: Column(
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final key in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: _KeyButton(
                          input: key,
                          preview: key == Command.equals ? shortAnswer : null,
                          active: key == activeOperator,
                          onPress: () => onPress(key),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.input,
    required this.preview,
    required this.active,
    required this.onPress,
  });

  final CalculatorKey input;
  final String? preview;
  final bool active;
  final VoidCallback onPress;

  String get _semantics => switch (input) {
    Command.clearEntry => 'Clear entry',
    Command.clearAll => 'All clear',
    Command.backspace => 'Backspace',
    Command.percent => 'Percent',
    Operation.divide => 'Divide',
    Operation.multiply => 'Multiply',
    Operation.subtract => 'Subtract',
    Operation.add => 'Add',
    Command.equals => preview == null ? 'Equals' : 'Equals $preview',
    Command.toggleSign => 'Toggle sign',
    Command.decimal => 'Decimal point',
    Digit() => input.symbol,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final accent = colors.calculatorAccent;
    final (background, foreground, fontSize) = switch (input) {
      Command.equals => (
        accent,
        colors.background,
        preview == null ? 32.0 : 24.0,
      ),
      Operation() when active => (accent, colors.background, 32.0),
      Operation() => (
        Color.lerp(colors.background, accent, 0.13)!,
        accent,
        32.0,
      ),
      Command.clearEntry ||
      Command.clearAll ||
      Command.backspace ||
      Command.percent => (colors.secondary, colors.secondaryForeground, 21.0),
      Digit() ||
      Command.decimal ||
      Command.toggleSign => (colors.background, colors.foreground, 26.0),
    };
    final border = background == colors.background ? colors.border : background;

    return FTappable(
      key: Key('btn-${input.symbol}'),
      onPress: onPress,
      semanticsLabel: _semantics,
      excludeSemantics: true,
      selected: active,
      builder: (context, states, child) {
        final pressed = states.contains(FTappableVariant.pressed);
        final hovered = states.contains(FTappableVariant.hovered);
        final focused = states.contains(FTappableVariant.focused);
        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: Color.lerp(
              background,
              foreground,
              pressed
                  ? 0.16
                  : hovered
                  ? 0.07
                  : 0,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: focused ? accent : border,
              width: focused ? 2 : 1,
            ),
          ),
          child: child,
        );
      },
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _label(context, foreground, fontSize),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, Color color, double size) {
    if (input == Command.backspace) {
      return Icon(FLucideIcons.delete, size: 24, color: color);
    }
    final label = Text(
      switch (input) {
        Command.equals when preview != null => '= $preview',
        Command.toggleSign => '±',
        Operation.subtract => '−',
        _ => input.symbol,
      },
      style: TextStyle(
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
    if (preview == null || MediaQuery.disableAnimationsOf(context)) {
      return label;
    }

    // Animate the preview's arrival once. Subsequent digits update in place.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Transform.translate(
        offset: Offset(0, 7 * (1 - t)),
        child: Opacity(opacity: 0.5 + 0.5 * t, child: child),
      ),
      child: label,
    );
  }
}
