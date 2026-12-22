import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/calculator_colors.dart';

class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.value,
    required this.hasError,
    required this.isResult,
  });

  final String expression;
  final String value;
  final bool hasError;
  final bool isResult;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 22, 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (expression.isNotEmpty)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  expression,
                  key: const Key('expression'),
                  style: theme.typography.body.lg.copyWith(
                    color: theme.colors.mutedForeground,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
          Flexible(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Semantics(
                label: 'Display',
                value: value,
                liveRegion: true,
                excludeSemantics: true,
                child: _value(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _value(BuildContext context) {
    final colors = context.theme.colors;
    final color = hasError ? colors.destructive : colors.foreground;
    if ((!isResult && !hasError) || MediaQuery.disableAnimationsOf(context)) {
      return _text(color);
    }

    // Keep a single live value. Interrupting the reveal with a new digit
    // removes the animation immediately, with no stale result underneath.
    return TweenAnimationBuilder<double>(
      key: ValueKey((hasError, expression)),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      builder: (_, t, _) {
        if (hasError) {
          final shake = math.sin(4 * math.pi * t) * (1 - t) * 7;
          return Transform.translate(
            offset: Offset(shake, 0),
            child: _text(color),
          );
        }

        final lift = Curves.easeOutBack.transform(t);
        return Transform.translate(
          offset: Offset(0, 10 * (1 - lift)),
          child: Transform.scale(
            alignment: Alignment.centerRight,
            scale: 0.86 + 0.14 * lift,
            child: _text(
              Color.lerp(
                colors.calculatorAccent,
                color,
                Curves.easeInOut.transform(t),
              )!,
            ),
          ),
        );
      },
    );
  }

  Widget _text(Color color) => Text(
    value,
    key: const Key('display'),
    maxLines: 1,
    style: TextStyle(
      fontSize: 72,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color,
      height: 1.15,
    ),
  );
}
