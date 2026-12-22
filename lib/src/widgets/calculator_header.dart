import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme_mode.dart';

class CalculatorHeader extends StatelessWidget {
  const CalculatorHeader({
    super.key,
    required this.mode,
    required this.onToggle,
    required this.onCopy,
  });

  final AppThemeMode mode;
  final VoidCallback onToggle;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final icon = switch (mode) {
      AppThemeMode.system => FLucideIcons.monitor,
      AppThemeMode.light => FLucideIcons.sun,
      AppThemeMode.dark => FLucideIcons.moon,
    };

    return LayoutBuilder(
      builder: (context, bounds) {
        final textSize = MediaQuery.textScalerOf(context).scale(14);
        final compact = bounds.maxWidth < 290 + textSize;
        final iconOnly = bounds.maxWidth < 145 + 2 * textSize;
        return Padding(
          padding: EdgeInsets.fromLTRB(compact ? 8 : 20, 12, 12, 4),
          child: Row(
            children: [
              if (compact)
                const Spacer()
              else ...[
                Icon(
                  FLucideIcons.calculator,
                  size: 20,
                  color: theme.colors.foreground,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Answare Calc',
                      style: theme.typography.body.lg.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colors.foreground,
                      ),
                    ),
                  ),
                ),
              ],
              FButton.icon(
                key: const Key('copy-btn'),
                variant: .ghost,
                semanticsLabel: 'Copy result',
                onPress: onCopy,
                child: const Icon(FLucideIcons.copy, size: 18),
              ),
              const SizedBox(width: 4),
              if (iconOnly)
                FButton.icon(
                  key: const Key('theme-toggle'),
                  variant: .secondary,
                  semanticsLabel: mode.semanticsLabel,
                  onPress: onToggle,
                  child: Icon(icon, size: 16),
                )
              else
                FButton(
                  key: const Key('theme-toggle'),
                  variant: .secondary,
                  size: .sm,
                  mainAxisSize: MainAxisSize.min,
                  semanticsLabel: mode.semanticsLabel,
                  onPress: onToggle,
                  prefix: Icon(icon, size: 16),
                  child: Text(mode.label, maxLines: 1),
                ),
            ],
          ),
        );
      },
    );
  }
}
