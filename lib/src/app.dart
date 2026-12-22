import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'calculator_page.dart';
import 'theme/app_theme_mode.dart';

/// Root application widget.
///
/// Uses Forui's neutral theme and follows system light/dark mode by default.
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key, this.initialThemeMode = AppThemeMode.system});

  final AppThemeMode initialThemeMode;

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  late AppThemeMode _themeMode = widget.initialThemeMode;

  void _setThemeMode(AppThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final brightness = switch (_themeMode) {
      AppThemeMode.system => platformBrightness,
      AppThemeMode.light => Brightness.light,
      AppThemeMode.dark => Brightness.dark,
    };

    // Neutral theme: clean, low-chroma palette that fits a utility calculator.
    final theme = brightness == Brightness.dark
        ? FTheme.neutral.dark.touch
        : FTheme.neutral.light.touch;

    return FTheme(
      data: theme,
      child: WidgetsApp(
        title: 'Answare Calc',
        color: theme.colors.background,
        debugShowCheckedModeBanner: false,
        textStyle: theme.typography.body.md.copyWith(
          color: theme.colors.foreground,
        ),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: FToaster(child: child ?? const SizedBox.shrink()),
        ),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
        ),
        home: CalculatorPage(
          themeMode: _themeMode,
          onThemeModeChanged: _setThemeMode,
        ),
      ),
    );
  }
}
