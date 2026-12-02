import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tito_calc/main.dart';

Future<void> tapKeys(WidgetTester tester, List<String> values) async {
  for (final v in values) {
    await tester.tap(find.byKey(Key('key_$v')));
  }
  await tester.pump();
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  testWidgets('shows the calculator with an initial state', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Hesabu'), findsOneWidget);
    expect(textOf(tester, 'expression'), '0');
  });

  testWidgets('evaluates an expression and clears', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tapKeys(tester, ['7', '+', '8']);
    expect(textOf(tester, 'expression'), '7+8');
    expect(textOf(tester, 'result'), '15'); // live preview

    await tapKeys(tester, ['=']);
    expect(textOf(tester, 'result'), '15');

    await tapKeys(tester, ['C']);
    expect(textOf(tester, 'expression'), '0');
  });

  testWidgets('backspace, sign toggle and percent', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tapKeys(tester, ['1', '2', '3', '⌫']);
    expect(textOf(tester, 'expression'), '12');
    await tapKeys(tester, ['±']);
    expect(textOf(tester, 'expression'), '-12');
    await tapKeys(tester, ['%', '=']);
    expect(textOf(tester, 'result'), '-0.12');
  });

  testWidgets('shows an error for division by zero', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tapKeys(tester, ['5', '÷', '0', '=']);
    expect(textOf(tester, 'result'), 'Cannot divide by zero');
  });

  testWidgets('scientific keys appear on demand', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byKey(const Key('key_sin(')), findsNothing);

    await tester.tap(find.byKey(const Key('scientific_button')));
    await tester.pump();
    expect(find.byKey(const Key('key_sin(')), findsOneWidget);

    await tapKeys(tester, ['√(', '9', '=']);
    expect(textOf(tester, 'result'), '3');

    expect(find.text('DEG'), findsOneWidget);
    await tester.tap(find.byKey(const Key('angle_button')));
    await tester.pump();
    expect(find.text('RAD'), findsOneWidget);
  });

  testWidgets('history lists results and can be reused and cleared',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tapKeys(tester, ['2', '×', '6', '=']);

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: find.byKey(const Key('history_item_0')),
          matching: find.text('2×6')),
      findsOneWidget,
    );
    expect(find.text('= 12'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_item_0')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'expression'), '12');

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('clear_history')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();
    expect(find.text('No calculations yet'), findsOneWidget);
  });

  testWidgets('theme can be toggled', (tester) async {
    await tester.pumpWidget(const MyApp());
    final before = Theme.of(tester.element(find.byType(Scaffold))).brightness;
    await tester.tap(find.byKey(const Key('theme_button')));
    await tester.pumpAndSettle();
    final after = Theme.of(tester.element(find.byType(Scaffold))).brightness;
    expect(after, isNot(before));
  });
}
