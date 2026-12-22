import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.value,
    required this.hasError,
  });

  final String expression;
  final String value;
  final bool hasError;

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
                child: Text(
                  value,
                  key: const Key('display'),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: hasError
                        ? theme.colors.destructive
                        : theme.colors.foreground,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
