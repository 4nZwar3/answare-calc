# Release Checklist

## App identity / metadata
- [x] App display names set (Android/iOS/macOS/Web)
- [x] Android application ID `net.answare.answare_calc` and Apple bundle ID `net.answare.answareCalc` reviewed
- [x] Version set in `pubspec.yaml` (`version: 1.0.0+1`)
- [x] MIT license added (`LICENSE`)
- [x] Privacy policy added (`PRIVACY.md`)

## Quality checks
- [x] `flutter analyze`
- [x] `flutter test`
- [x] `flutter test --platform chrome`
- [x] Manual smoke test on Android emulator/device
- [x] Manual smoke test on iOS simulator/device
- [x] Manual smoke test on macOS
- [ ] Manual smoke test on Chrome (keyboard + resize + copy/paste)

## Platform release tasks
- [ ] Android: create upload keystore and configure release signing
- [ ] iOS/macOS: configure Apple signing/team/profiles in Xcode
- [x] Generate launcher icons from `assets/icon/icon.png` (`dart run flutter_launcher_icons`)
- [x] Verify app icon assets generated for Android/iOS/Web/macOS (visual check recommended)
- [ ] Add a support contact to `PRIVACY.md`
- [ ] Capture store screenshots / marketing metadata

## Functional smoke tests (manual)
- [x] Basic operations (+ - × ÷ =)
- [x] Decimal, percent, sign toggle, backspace, clear
- [x] Divide by zero shows error and recovers
- [ ] Keyboard input (desktop/web)
- [ ] Copy button and Ctrl/Cmd+C
- [ ] Paste number (Ctrl/Cmd+V)
- [x] Light/dark follows system by default; manual toggle works
- [x] Layout works in portrait/landscape and small/large windows
