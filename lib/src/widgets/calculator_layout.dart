import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Uses the safe area to decide when the display should sit beside the keys.
class CalculatorLayout extends StatelessWidget {
  const CalculatorLayout({
    super.key,
    required this.header,
    required this.display,
    required this.keypad,
  });

  final Widget header;
  final Widget display;
  final Widget keypad;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxHeight < 500 && bounds.maxWidth >= 480;
            final framed = bounds.maxWidth >= 600 && !wide;
            final content = wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            header,
                            Expanded(child: display),
                          ],
                        ),
                      ),
                      Expanded(flex: 3, child: keypad),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      Expanded(flex: 1, child: display),
                      Expanded(flex: 3, child: keypad),
                    ],
                  );

            return ColoredBox(
              color: framed ? colors.secondary : colors.background,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(framed ? 16 : 0),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: wide ? 920 : 480,
                      maxHeight: 740,
                    ),
                    decoration: framed
                        ? BoxDecoration(
                            color: colors.background,
                            border: Border.all(color: colors.border),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0C000000),
                                blurRadius: 22,
                                offset: Offset(0, 6),
                              ),
                            ],
                          )
                        : null,
                    child: content,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
