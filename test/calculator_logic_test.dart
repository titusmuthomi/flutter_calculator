import 'package:flutter_test/flutter_test.dart';
import 'package:tito_calc/calculator_logic.dart';

String calc(String input, {bool degrees = true}) => ExpressionEvaluator.format(
    ExpressionEvaluator(degrees: degrees).evaluate(input));

CalculatorModel typed(String keys, {List<String>? tokens}) {
  final m = CalculatorModel();
  for (final k in tokens ?? keys.split('')) {
    m.press(k);
  }
  return m;
}

void main() {
  group('ExpressionEvaluator', () {
    test('precedence and parentheses', () {
      expect(calc('2+3×4'), '14');
      expect(calc('(2+3)×4'), '20');
      expect(calc('10-4-3'), '3');
      expect(calc('100÷5÷2'), '10');
    });

    test('unary minus and power', () {
      expect(calc('-2^2'), '-4');
      expect(calc('2^3^2'), '512');
      expect(calc('2^-1'), '0.5');
      expect(calc('5×-3'), '-15');
    });

    test('decimals avoid floating point noise', () {
      expect(calc('0.1+0.2'), '0.3');
      expect(calc('1÷4'), '0.25');
      expect(calc('.5+5.'), '5.5');
    });

    test('percent and factorial', () {
      expect(calc('50%'), '0.5');
      expect(calc('200×10%'), '20');
      expect(calc('5!'), '120');
      expect(calc('0!'), '1');
    });

    test('functions and constants', () {
      expect(calc('sin(30)'), '0.5');
      expect(calc('cos(90)'), '0');
      expect(calc('tan(45)'), '1');
      expect(calc('sin(π÷2)', degrees: false), '1');
      expect(calc('√(16)'), '4');
      expect(calc('log(1000)'), '3');
      expect(calc('ln(e)'), '1');
      expect(calc('2×π'), '6.28318530718');
    });

    test('missing closing parentheses are added', () {
      expect(calc('(2+3'), '5');
      expect(calc('√(9'), '3');
    });

    test('large results use exponent notation that can be parsed back', () {
      final big = calc('10^20');
      expect(big, '1e+20');
      expect(calc('$big+0'), '1e+20');
    });

    test('errors', () {
      void expectError(String input, String message) {
        expect(
          () => ExpressionEvaluator().evaluate(input),
          throwsA(isA<CalculatorException>()
              .having((e) => e.message, 'message', message)),
        );
      }

      expectError('1÷0', 'Cannot divide by zero');
      expectError('√(-1)', 'Math error');
      expectError('ln(0)', 'Math error');
      expectError('tan(90)', 'Math error');
      expectError('2.5!', 'Invalid factorial input');
      expectError('5+', 'Invalid expression');
      expectError('()', 'Invalid expression');
      expectError('1.2.3', 'Invalid number');
      expectError('foo(1)', 'Invalid expression');
      expectError('', 'Empty expression');
    });
  });

  group('CalculatorModel', () {
    test('basic calculation and history', () {
      final m = typed('7+8=');
      expect(m.expression, '7+8');
      expect(m.result, '15');
      expect(m.history.single.expression, '7+8');
      expect(m.history.single.result, '15');
    });

    test('leading zeros are collapsed', () {
      expect(typed('007').expression, '7');
      expect(typed('5+03').expression, '5+3');
    });

    test('only one decimal point per number', () {
      expect(typed('1.2.3').expression, '1.23');
      expect(typed('.').expression, '0.');
      expect(typed('1+.').expression, '1+0.');
    });

    test('operators replace each other', () {
      expect(typed('5+×').expression, '5×');
      expect(typed('5×-').expression, '5×-');
      expect(typed('5×-+').expression, '5+');
      expect(typed('-5').expression, '-5');
    });

    test('result can be continued with an operator or replaced by a digit', () {
      final m = typed('2+3=');
      m.press('×');
      m.press('4');
      expect(m.expression, '5×4');
      m.press('=');
      expect(m.result, '20');
      m.press('9');
      expect(m.expression, '9');
      expect(m.result, '');
    });

    test('preview shows live result', () {
      expect(typed('2+3').preview, '5');
      expect(typed('5').preview, '');
      expect(typed('5+').preview, '5');
    });

    test('backspace removes whole function tokens', () {
      final m = typed('', tokens: ['sin(', '3']);
      m.press('⌫');
      expect(m.expression, 'sin(');
      m.press('⌫');
      expect(m.expression, '0');
      m.press('⌫');
      expect(m.expression, '0');
    });

    test('toggle sign', () {
      final m = typed('5');
      m.press('±');
      expect(m.expression, '-5');
      m.press('±');
      expect(m.expression, '5');
      final n = typed('5-3');
      n.press('±');
      expect(n.expression, '5+3');
      n.press('±');
      expect(n.expression, '5-3');
      final z = typed('0');
      z.press('±');
      expect(z.expression, '0');
    });

    test('toggle sign works on a result', () {
      final m = typed('2+3=');
      m.press('±');
      expect(m.expression, '-5');
      expect(m.justEvaluated, false);
    });

    test('parentheses and implicit multiplication', () {
      final m = typed('', tokens: ['2', '(', '3', ')', '4', '=']);
      expect(m.expression, '2×(3)×4');
      expect(m.result, '24');
      expect(typed('', tokens: ['π', '2']).expression, 'π×2');
      expect(typed(')').expression, '0');
      expect(typed('', tokens: ['(', ')']).expression, '(');
    });

    test('auto closes parentheses on equals', () {
      final m = typed('', tokens: ['(', '2', '+', '3', '=']);
      expect(m.expression, '(2+3)');
      expect(m.result, '5');
    });

    test('percent and factorial need an operand', () {
      expect(typed('%').expression, '0%');
      expect(typed('5%').expression, '5%');
      expect(typed('5!').expression, '5!');
      expect(typed('+!').expression, '0+');
    });

    test('errors are reported and can be edited away', () {
      final m = typed('1÷0=');
      expect(m.error, 'Cannot divide by zero');
      expect(m.history, isEmpty);
      m.press('⌫');
      expect(m.error, isNull);
      expect(m.expression, '1÷');
    });

    test('degrees and radians', () {
      final m = typed('', tokens: ['sin(', '3', '0', '=']);
      expect(m.result, '0.5');
      final r = CalculatorModel()..toggleDegrees();
      r.press('x'); // unknown keys are ignored
      expect(r.degrees, false);
      expect(r.expression, '0');
    });

    test('history is capped, loadable and clearable', () {
      final m = CalculatorModel();
      for (var i = 0; i < 60; i++) {
        m.press('1');
        m.press('+');
        m.press('1');
        m.press('=');
        m.press('C');
      }
      expect(m.history.length, CalculatorModel.maxHistory);
      m.loadHistory(m.history.first);
      expect(m.expression, '2');
      m.clearHistory();
      expect(m.history, isEmpty);
    });

    test('expression length is limited', () {
      final m = CalculatorModel();
      for (var i = 0; i < 200; i++) {
        m.press('1');
      }
      expect(m.expression.length, CalculatorModel.maxLength);
    });
  });
}
