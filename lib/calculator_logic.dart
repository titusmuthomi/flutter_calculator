import 'dart:math' as math;

/// Error raised when an expression cannot be evaluated.
class CalculatorException implements Exception {
  const CalculatorException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A recursive-descent evaluator for calculator expressions.
///
/// Supported syntax: `+ - × ÷ * /`, `^` (right associative), postfix `%`
/// (divides by 100) and `!`, parentheses, unary `+`/`-`, the constants `π`
/// and `e`, and the functions `sin cos tan ln log √`.
class ExpressionEvaluator {
  ExpressionEvaluator({this.degrees = true});

  /// Whether trigonometric functions take degrees (otherwise radians).
  final bool degrees;

  String _s = '';
  int _i = 0;

  /// Appends any missing closing parentheses.
  static String closeParens(String input) {
    var open = 0;
    for (var k = 0; k < input.length; k++) {
      if (input[k] == '(') open++;
      if (input[k] == ')') open--;
    }
    return open > 0 ? input + ')' * open : input;
  }

  /// Formats a value for display: 12 significant digits, no trailing ".0".
  static String format(double v) {
    if (v.isNaN || v.isInfinite) {
      throw const CalculatorException('Math error');
    }
    if (v.abs() < 1e-12) return '0';
    final r = double.parse(v.toStringAsPrecision(12));
    if (r == r.truncateToDouble() && r.abs() < 1e15) {
      return r.toInt().toString();
    }
    return r.toString();
  }

  double evaluate(String input) {
    _s = closeParens(input.replaceAll(' ', ''));
    _i = 0;
    if (_s.isEmpty) throw const CalculatorException('Empty expression');
    final v = _expr();
    if (_i < _s.length) throw const CalculatorException('Invalid expression');
    return _checked(v);
  }

  String? get _peek => _i < _s.length ? _s[_i] : null;

  double _checked(double v) {
    if (v.isNaN || v.isInfinite) {
      throw const CalculatorException('Math error');
    }
    return v.abs() < 1e-12 ? 0.0 : v;
  }

  double _expr() {
    var v = _term();
    while (true) {
      final c = _peek;
      if (c == '+') {
        _i++;
        v += _term();
      } else if (c == '-' || c == '−') {
        _i++;
        v -= _term();
      } else {
        return v;
      }
    }
  }

  double _term() {
    var v = _unary();
    while (true) {
      final c = _peek;
      if (c == '×' || c == '*') {
        _i++;
        v *= _unary();
      } else if (c == '÷' || c == '/') {
        _i++;
        final d = _unary();
        if (d == 0) throw const CalculatorException('Cannot divide by zero');
        v /= d;
      } else {
        return v;
      }
    }
  }

  double _unary() {
    final c = _peek;
    if (c == '-' || c == '−') {
      _i++;
      return -_unary();
    }
    if (c == '+') {
      _i++;
      return _unary();
    }
    return _power();
  }

  double _power() {
    final base = _postfix();
    if (_peek == '^') {
      _i++;
      final exponent = _unary();
      return _checked(math.pow(base, exponent).toDouble());
    }
    return base;
  }

  double _postfix() {
    var v = _primary();
    while (true) {
      final c = _peek;
      if (c == '%') {
        _i++;
        v /= 100;
      } else if (c == '!') {
        _i++;
        v = _factorial(v);
      } else {
        return v;
      }
    }
  }

  double _primary() {
    final c = _peek;
    if (c == null) throw const CalculatorException('Invalid expression');
    if (c == '(') {
      _i++;
      final v = _expr();
      _expect(')');
      return v;
    }
    if (c == 'π') {
      _i++;
      return math.pi;
    }
    if (_isDigit(c) || c == '.') return _number();
    if (c == '√') {
      _i++;
      return _call('√');
    }
    if (_isLetter(c)) {
      final start = _i;
      while (_i < _s.length && _isLetter(_s[_i])) {
        _i++;
      }
      final name = _s.substring(start, _i);
      if (name == 'e') return math.e;
      return _call(name);
    }
    throw const CalculatorException('Invalid expression');
  }

  double _call(String name) {
    if (!const ['sin', 'cos', 'tan', 'ln', 'log', '√'].contains(name)) {
      throw const CalculatorException('Invalid expression');
    }
    _expect('(');
    final x = _expr();
    _expect(')');
    switch (name) {
      case 'sin':
        return math.sin(_toRadians(x));
      case 'cos':
        return math.cos(_toRadians(x));
      case 'tan':
        if (degrees && (x - 90) % 180 == 0) {
          throw const CalculatorException('Math error');
        }
        return math.tan(_toRadians(x));
      case 'ln':
        if (x <= 0) throw const CalculatorException('Math error');
        return math.log(x);
      case 'log':
        if (x <= 0) throw const CalculatorException('Math error');
        return math.log(x) / math.ln10;
      default:
        if (x < 0) throw const CalculatorException('Math error');
        return math.sqrt(x);
    }
  }

  double _toRadians(double x) => degrees ? x * math.pi / 180 : x;

  double _factorial(double v) {
    if (v < 0 || v != v.truncateToDouble() || v > 170) {
      throw const CalculatorException('Invalid factorial input');
    }
    var r = 1.0;
    for (var k = 2; k <= v; k++) {
      r *= k;
    }
    return r;
  }

  void _expect(String ch) {
    if (_peek != ch) throw const CalculatorException('Invalid expression');
    _i++;
  }

  double _number() {
    final start = _i;
    while (_i < _s.length && (_isDigit(_s[_i]) || _s[_i] == '.')) {
      _i++;
    }
    // Optional exponent, e.g. 1e+20 (produced when formatting large results).
    if (_i < _s.length && (_s[_i] == 'e' || _s[_i] == 'E')) {
      var j = _i + 1;
      if (j < _s.length && (_s[j] == '+' || _s[j] == '-')) j++;
      if (j < _s.length && _isDigit(_s[j])) {
        while (j < _s.length && _isDigit(_s[j])) {
          j++;
        }
        _i = j;
      }
    }
    final v = double.tryParse(_s.substring(start, _i));
    if (v == null) throw const CalculatorException('Invalid number');
    return v;
  }

  static bool _isDigit(String c) {
    final u = c.codeUnitAt(0);
    return u >= 48 && u <= 57;
  }

  static bool _isLetter(String c) {
    final u = c.codeUnitAt(0);
    return u >= 97 && u <= 122;
  }
}

/// One finished calculation.
class HistoryEntry {
  const HistoryEntry(this.expression, this.result);

  final String expression;
  final String result;
}

/// The calculator state machine, independent of any widgets.
class CalculatorModel {
  static const int maxLength = 100;
  static const int maxHistory = 50;

  static const List<String> _operators = ['+', '-', '×', '÷', '^'];
  static const List<String> _functions = [
    'sin(',
    'cos(',
    'tan(',
    'ln(',
    'log(',
    '√(',
  ];
  static final RegExp _digit = RegExp(r'^[0-9]$');
  // Characters after which an operand has "ended" (a value was just entered).
  static final RegExp _ender = RegExp(r'^[0-9)%!πe]$');

  /// The expression being edited (or, after "=", the one just evaluated).
  String expression = '0';

  /// The final result after "=", otherwise empty.
  String result = '';

  /// A message when the last evaluation failed.
  String? error;

  bool degrees = true;
  bool justEvaluated = false;
  final List<HistoryEntry> history = [];

  /// Live result of the expression being typed, or '' if not computable.
  String get preview {
    if (justEvaluated || error != null) return '';
    try {
      final s = ExpressionEvaluator.format(
          ExpressionEvaluator(degrees: degrees).evaluate(_trimmed()));
      return s == expression ? '' : s;
    } on CalculatorException {
      return '';
    }
  }

  String get _last =>
      expression.isEmpty ? '' : expression[expression.length - 1];

  void press(String key) {
    switch (key) {
      case 'C':
        clear();
        return;
      case '⌫':
        backspace();
        return;
      case '±':
        toggleSign();
        return;
      case '=':
        evaluate();
        return;
    }
    if (_digit.hasMatch(key)) {
      _enterDigit(key);
    } else if (key == '.') {
      _enterDot();
    } else if (_operators.contains(key)) {
      _enterOperator(key);
    } else if (key == '%' || key == '!') {
      _enterPostfix(key);
    } else if (key == ')') {
      _enterClose();
    } else if (key == '(' ||
        key == 'π' ||
        key == 'e' ||
        _functions.contains(key)) {
      _enterOperand(key);
    }
  }

  void clear() {
    expression = '0';
    result = '';
    error = null;
    justEvaluated = false;
  }

  void backspace() {
    error = null;
    if (justEvaluated) {
      justEvaluated = false;
      result = '';
    }
    for (final f in _functions) {
      if (expression.endsWith(f)) {
        expression = expression.substring(0, expression.length - f.length);
        if (expression.isEmpty) expression = '0';
        return;
      }
    }
    expression = expression.substring(0, expression.length - 1);
    if (expression.isEmpty) expression = '0';
  }

  void toggleSign() {
    _beginEdit();
    final seg = _currentNumber();
    if (seg.isEmpty || (double.tryParse(seg) == 0 && expression == seg)) {
      return;
    }
    final start = expression.length - seg.length;
    final prev = start > 0 ? expression[start - 1] : '';
    final head = expression.substring(0, start > 0 ? start - 1 : 0);
    if (prev == '-') {
      final binary = start > 1 && _ender.hasMatch(expression[start - 2]);
      expression = head + (binary ? '+' : '') + seg;
    } else if (prev == '+') {
      expression = '$head-$seg';
    } else {
      expression = '${expression.substring(0, start)}-$seg';
    }
  }

  void toggleDegrees() => degrees = !degrees;

  void clearHistory() => history.clear();

  void loadHistory(HistoryEntry entry) {
    expression = entry.result;
    result = '';
    error = null;
    justEvaluated = false;
  }

  void evaluate() {
    if (justEvaluated) return;
    error = null;
    final src = _trimmed();
    if (src.isEmpty) return;
    try {
      final r = ExpressionEvaluator.format(
          ExpressionEvaluator(degrees: degrees).evaluate(src));
      if (r != src) {
        history.insert(0, HistoryEntry(src, r));
        if (history.length > maxHistory) history.removeLast();
      }
      expression = src;
      result = r;
      justEvaluated = true;
    } on CalculatorException catch (e) {
      error = e.message;
      result = '';
    }
  }

  /// Expression without trailing operators, with parentheses closed.
  String _trimmed() {
    var s = expression;
    while (s.isNotEmpty && _operators.contains(s[s.length - 1])) {
      s = s.substring(0, s.length - 1);
    }
    return ExpressionEvaluator.closeParens(s);
  }

  /// Prepares for an edit. After "=", either continues from the result or
  /// (with [fresh]) starts a new expression.
  void _beginEdit({bool fresh = false}) {
    error = null;
    if (justEvaluated) {
      expression = fresh ? '0' : result;
      result = '';
      justEvaluated = false;
    }
  }

  String _currentNumber() => RegExp(r'[0-9.]+$').stringMatch(expression) ?? '';

  bool get _full => expression.length >= maxLength;

  void _enterDigit(String d) {
    _beginEdit(fresh: true);
    if (_currentNumber() == '0') {
      expression = expression.substring(0, expression.length - 1) + d;
    } else if (_full) {
      return;
    } else {
      final needsTimes = _ender.hasMatch(_last) && !_digit.hasMatch(_last);
      expression += (needsTimes ? '×' : '') + d;
    }
  }

  void _enterDot() {
    _beginEdit(fresh: true);
    final seg = _currentNumber();
    if (seg.contains('.') || _full) return;
    if (seg.isNotEmpty) {
      expression += '.';
    } else {
      expression += _ender.hasMatch(_last) ? '×0.' : '0.';
    }
  }

  void _enterOperator(String op) {
    _beginEdit();
    final last = _last;
    if (op == '-' && (last == '×' || last == '÷' || last == '^' || last == '(')) {
      if (!_full) expression += op;
      return;
    }
    if (last == '(') return;
    if (op == '-' && expression == '0') {
      expression = '-';
      return;
    }
    var base = expression;
    while (base.isNotEmpty && _operators.contains(base[base.length - 1])) {
      base = base.substring(0, base.length - 1);
    }
    if (base.isEmpty) {
      if (op == '-') expression = '-';
      return;
    }
    if (base.length >= maxLength) return;
    expression = base + op;
  }

  void _enterPostfix(String p) {
    _beginEdit();
    if (_ender.hasMatch(_last) && !_full) expression += p;
  }

  void _enterClose() {
    _beginEdit();
    final open = '('.allMatches(expression).length -
        ')'.allMatches(expression).length;
    if (open > 0 && (_ender.hasMatch(_last) || _last == '.') && !_full) {
      expression += ')';
    }
  }

  void _enterOperand(String token) {
    _beginEdit(fresh: true);
    if (_full) return;
    if (expression == '0') {
      expression = token;
    } else {
      expression += (_ender.hasMatch(_last) ? '×' : '') + token;
    }
  }
}
