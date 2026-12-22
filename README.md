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
- As you enter the second number, the `=` key previews answers up to five characters long. Pressing it leaves the completed equation above the result until you start the next calculation.
- The preview and result animate briefly. The app follows your device's reduced motion setting.
- Use **C** to replace the current entry while keeping a pending operation. Use **AC**, Escape or the C key to reset the calculation. Backspace and Delete remove a digit.
- **±** changes the sign. **%** divides the displayed number by 100.
- Use the copy icon or Ctrl/Cmd+C to copy a result. Ctrl/Cmd+V pastes a number, including a second operand. The app accepts scientific notation and grouped numbers such as `1,234.5`.
- **Auto** follows the system appearance. The theme button cycles through Auto, Light and Dark for the current session.
- On short, wide screens the display moves beside the keypad. Rotating the device preserves the current calculation.

## Development

`lib/main.dart` starts the app. Under `lib/src/`, `app.dart` controls the theme and `calculator_page.dart` connects the widgets to the engine and clipboard.

- **Calculation rules** live in `calculator/calculator_engine.dart`. The entry owns editing rules so values like `2.00` keep their typed form. The engine keeps full `double` precision for arithmetic. Its immutable `Readout` gives the display and clipboard a consistent value, expression and state. Errors cannot be copied.
- **Input** from the keypad and keyboard uses the same digits, operations and commands in `calculator/calculator_key.dart`. Each binary operation defines its arithmetic there. Keyboard shortcuts and numpad mappings live in `calculator/keyboard_input.dart`.
- **Presentation** lives in `widgets/`. The keypad controls the key arrangement, styling and accessibility labels. The layout can move the display beside the keypad without changing calculation state.
- **Clipboard timing** belongs to `calculator_page.dart`. A delayed paste is discarded if a calculator key or another paste has since taken precedence. Theme changes and resizing leave the request intact.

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
