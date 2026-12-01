import 'package:flutter_test/flutter_test.dart';

import 'package:tito_calc/main.dart';

void main() {
  testWidgets('Calculator evaluates an expression', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hesabu'), findsOneWidget);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('8'));
    await tester.pump();
    expect(find.text('7+8'), findsOneWidget);

    await tester.tap(find.text('='));
    await tester.pump();
    expect(find.text('15'), findsOneWidget);

    await tester.tap(find.text('C'));
    await tester.pump();
    expect(find.text('0'), findsNWidgets(2));
  });
}
