enum AppThemeMode {
  system,
  light,
  dark;

  AppThemeMode next() => switch (this) {
    AppThemeMode.system => AppThemeMode.light,
    AppThemeMode.light => AppThemeMode.dark,
    AppThemeMode.dark => AppThemeMode.system,
  };

  String get label => switch (this) {
    AppThemeMode.system => 'Auto',
    AppThemeMode.light => 'Light',
    AppThemeMode.dark => 'Dark',
  };

  String get semanticsLabel => 'Theme $label. Switch to ${next().label}';
}
