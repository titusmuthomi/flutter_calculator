# Hesabu (tito_calc)

A calculator app built with Flutter: basic arithmetic, a scientific keypad,
calculation history and light/dark themes. It has no third-party runtime
dependencies; expressions are evaluated by a small built-in parser.

## Features

- Arithmetic: `+`, `-`, `×`, `÷`, decimals, parentheses.
- Editing: `C` (clear), `⌫` (backspace, removes a whole function such as
  `sin(` at once), `±` (toggle sign of the current number), `%` (divides by 100).
- Scientific keys (toggle with the function icon in the app bar): `sin`, `cos`,
  `tan`, `ln`, `log` (base 10), `√`, `xʸ`, `x!`, `π`, `e`, with a DEG/RAD switch.
- Live preview of the result while typing; press `=` to commit it.
- Continue calculating from a result (press an operator), or start fresh by
  typing a digit.
- History (clock icon): the last 50 calculations; tap one to reuse its result,
  or clear the list.
- Light and dark theme (toggle in the app bar; follows the system by default).
- Friendly errors instead of crashes: division by zero, `√` of a negative
  number, `ln(0)`, invalid factorial input, malformed expressions.

Details: trailing operators are ignored on `=` and missing `)` are added
automatically; implicit multiplication is inserted (`2(3)` becomes `2×(3)`);
`%` is a plain divide by 100 (`200×10%` is 20; `50+10%` is 50.1); results are
rounded to 12 significant digits (`0.1+0.2` shows `0.3`); expressions are
limited to 100 characters. History is kept in memory only.

## Project layout

- `lib/calculator_logic.dart` - `ExpressionEvaluator` (recursive-descent
  parser), `CalculatorModel` (input state machine, history) and
  `CalculatorException`. Pure Dart, no Flutter imports.
- `lib/main.dart` - `MyApp` (theme) and `SimpleCalculator` (UI).
- `test/calculator_logic_test.dart` - unit tests for the evaluator and model.
- `test/widget_test.dart` - widget tests for the UI flows.

## Setup

1. Install Flutter (a release bundling Dart >= 2.19.2 and < 3.0.0, matching the
   `sdk` constraint in `pubspec.yaml`) and run `flutter doctor`.
2. `flutter pub get`
3. `flutter run` (pick a device or `-d chrome`), or `flutter build apk` /
   `flutter build web`.

## Tests

`flutter test` runs both suites:

- `test/calculator_logic_test.dart`: evaluator (precedence, unary minus, power,
  percent, factorial, functions, DEG/RAD, number formatting, every error) and
  model (digit/dot/operator rules, backspace, sign toggle, history cap,
  parentheses, preview, length limit).
- `test/widget_test.dart`: calculating, clearing, backspace/sign/percent, error
  display, scientific panel and DEG/RAD switch, history sheet, theme toggle.

The test suites were written without access to a Flutter toolchain and have
only been checked by reading; run them once after cloning.

## Release signing (Android)

Release builds are signed with `android/key.properties` (keys `storeFile`,
`storePassword`, `keyAlias`, `keyPassword`; the file is git-ignored) when it
exists, and with the debug key otherwise so `flutter run --release` works.

## Known limitations

- History and theme choice are not persisted between launches.
- `%` always divides by 100 (no "percentage of the left operand" behaviour).
- The application/bundle ID is `com.hesabu.calculator` on Android, iOS, macOS
  and Linux. Change it everywhere if you publish under your own domain. The Dart
  package name stays `tito_calc`.
- Release signing needs your own keystore (`android/key.properties`); store
  signing and app-store accounts cannot be provided in the repository.
- The `TODO` comments in `linux/flutter/CMakeLists.txt` and
  `windows/flutter/CMakeLists.txt` come from the Flutter tool's generated
  templates and are overwritten by it, so they are left as they are.
- Results are limited to 12 significant digits (double precision).
