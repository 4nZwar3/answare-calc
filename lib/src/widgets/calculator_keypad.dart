import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({
    super.key,
    required this.onPress,
    required this.clearLabel,
    required this.activeOperator,
  });

  final ValueChanged<String> onPress;
  final String clearLabel;
  final String? activeOperator;

  @override
  Widget build(BuildContext context) {
    final rows = [
      [clearLabel, '⌫', '%', '÷'],
      const ['7', '8', '9', '×'],
      const ['4', '5', '6', '-'],
      const ['1', '2', '3', '+'],
      const ['+/-', '0', '.', '='],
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
                  for (final label in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: _KeyButton(
                          label: label,
                          active: label == activeOperator,
                          onPress: () => onPress(label),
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
    required this.label,
    required this.active,
    required this.onPress,
  });

  final String label;
  final bool active;
  final VoidCallback onPress;

  String get _semantics => switch (label) {
    'C' => 'Clear entry',
    'AC' => 'All clear',
    '⌫' => 'Backspace',
    '%' => 'Percent',
    '÷' => 'Divide',
    '×' => 'Multiply',
    '-' => 'Subtract',
    '+' => 'Add',
    '=' => 'Equals',
    '+/-' => 'Toggle sign',
    '.' => 'Decimal point',
    _ => label,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final dark = colors.brightness == Brightness.dark;
    final accent = dark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E);
    final operation = const {'÷', '×', '-', '+'}.contains(label);
    final function = const {'C', 'AC', '⌫', '%'}.contains(label);
    final (background, foreground) = switch (label) {
      '=' => (colors.primary, colors.primaryForeground),
      _ when active => (accent, colors.background),
      _ when operation => (
        Color.lerp(colors.background, accent, 0.13)!,
        accent,
      ),
      _ when function => (colors.secondary, colors.secondaryForeground),
      _ => (colors.background, colors.foreground),
    };
    final border = (operation || function || label == '=')
        ? background
        : colors.border;

    return FTappable(
      key: Key('btn-$label'),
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
            child: label == '⌫'
                ? Icon(FLucideIcons.delete, size: 24, color: foreground)
                : Text(
                    switch (label) {
                      '+/-' => '±',
                      '-' => '−',
                      _ => label,
                    },
                    style: TextStyle(
                      fontSize: operation || label == '='
                          ? 32
                          : function
                          ? 21
                          : 26,
                      height: 1.1,
                      fontWeight: FontWeight.w500,
                      color: foreground,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
