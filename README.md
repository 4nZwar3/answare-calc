# Answare Calc

A responsive calculator built with Flutter and [Forui](https://forui.dev/). It runs on Android, iOS, macOS and the web. Calculations stay on the device.

## Run locally

Use Flutter 3.50 or later with Dart 3.14 or later. Start your simulator or emulator before choosing a mobile target.

```sh
flutter pub get
flutter devices
flutter run
```

With multiple devices connected, select a target at the prompt or pass its name or ID from `flutter devices`. These examples use a Mac with Xcode, an iPhone simulator and an Android emulator.

```sh
flutter run -d macos
flutter run -d chrome
flutter run -d "iPhone 18 Pro"
flutter run -d emulator-5554
```

To see which virtual devices are installed, run `flutter emulators`. Use `flutter emulators --launch <id>` for Android. On a Mac, use `xcrun simctl list devices available` and `xcrun simctl boot "iPhone 18 Pro"` with the name of an installed simulator.

## Controls

- Enter numbers with the keypad or keyboard. Use `+`, `-`, `*` or `/` and press Enter or `=` to calculate. Chained operations run from left to right.
- Use **C** to replace the current entry while keeping a pending operation. Use **AC**, Escape or the C key to reset the calculation. Backspace and Delete remove a digit.
- **±** changes the sign. **%** divides the displayed number by 100.
- Use the copy icon or Ctrl/Cmd+C to copy a result. Ctrl/Cmd+V pastes a number, including a second operand. The app accepts scientific notation and grouped numbers such as `1,234.5`.
- **Auto** follows the system appearance. The theme button cycles through Auto, Light and Dark for the current session.
- On short, wide screens the display moves beside the keypad. Rotating the device preserves the current calculation.

## Development

`lib/main.dart` starts the app. In `lib/src/`, `app.dart` controls the theme and `calculator_page.dart` connects input to the UI. The calculation engine, keyboard mapping and clipboard parsing live in `calculator/`. The responsive layout, header, display and keypad live in `widgets/`.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter test --platform chrome
```

The engine tests cover calculation state and number parsing. Widget tests cover the keypad, keyboard, clipboard, accessibility, theme switching and resizing.

## Build and release

```sh
flutter build web
flutter build apk
flutter build ios
flutter build macos
```

To regenerate launcher icons from `assets/icon/icon.png`, run `dart run flutter_launcher_icons`. Review the [release checklist](RELEASE_CHECKLIST.md) and [privacy policy](PRIVACY.md) before publishing.

## License

[MIT](LICENSE)
