import 'package:flutter/material.dart';

import 'calculator_logic.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme(Brightness current) {
    setState(() {
      _themeMode =
          current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hesabu',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: SimpleCalculator(onToggleTheme: _toggleTheme),
    );
  }
}

enum _KeyKind { digit, operator, function, action, equals }

class _CalcKey {
  const _CalcKey(this.value, this.kind, {this.label, this.icon});

  final String value;
  final _KeyKind kind;
  final String? label;
  final IconData? icon;
}

class SimpleCalculator extends StatefulWidget {
  const SimpleCalculator({super.key, required this.onToggleTheme});

  /// Called with the current brightness when the theme button is pressed.
  final void Function(Brightness current) onToggleTheme;

  @override
  State<SimpleCalculator> createState() => _SimpleCalculatorState();
}

class _SimpleCalculatorState extends State<SimpleCalculator> {
  final CalculatorModel _model = CalculatorModel();
  bool _scientific = false;

  static const List<List<_CalcKey>> _scientificRows = [
    [
      _CalcKey('sin(', _KeyKind.function, label: 'sin'),
      _CalcKey('cos(', _KeyKind.function, label: 'cos'),
      _CalcKey('tan(', _KeyKind.function, label: 'tan'),
      _CalcKey('√(', _KeyKind.function, label: '√'),
    ],
    [
      _CalcKey('ln(', _KeyKind.function, label: 'ln'),
      _CalcKey('log(', _KeyKind.function, label: 'log'),
      _CalcKey('^', _KeyKind.function, label: 'xʸ'),
      _CalcKey('!', _KeyKind.function, label: 'x!'),
    ],
    [
      _CalcKey('(', _KeyKind.function, label: '('),
      _CalcKey(')', _KeyKind.function, label: ')'),
      _CalcKey('π', _KeyKind.function, label: 'π'),
      _CalcKey('e', _KeyKind.function, label: 'e'),
    ],
  ];

  static const List<List<_CalcKey>> _basicRows = [
    [
      _CalcKey('C', _KeyKind.action),
      _CalcKey('⌫', _KeyKind.action, icon: Icons.backspace_outlined),
      _CalcKey('%', _KeyKind.action),
      _CalcKey('÷', _KeyKind.operator),
    ],
    [
      _CalcKey('7', _KeyKind.digit),
      _CalcKey('8', _KeyKind.digit),
      _CalcKey('9', _KeyKind.digit),
      _CalcKey('×', _KeyKind.operator),
    ],
    [
      _CalcKey('4', _KeyKind.digit),
      _CalcKey('5', _KeyKind.digit),
      _CalcKey('6', _KeyKind.digit),
      _CalcKey('-', _KeyKind.operator),
    ],
    [
      _CalcKey('1', _KeyKind.digit),
      _CalcKey('2', _KeyKind.digit),
      _CalcKey('3', _KeyKind.digit),
      _CalcKey('+', _KeyKind.operator),
    ],
    [
      _CalcKey('±', _KeyKind.digit),
      _CalcKey('0', _KeyKind.digit),
      _CalcKey('.', _KeyKind.digit),
      _CalcKey('=', _KeyKind.equals),
    ],
  ];

  void _press(String value) => setState(() => _model.press(value));

  void _showHistory() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final entries = _model.history;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('History'),
                  trailing: TextButton.icon(
                    key: const Key('clear_history'),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Clear'),
                    onPressed: entries.isEmpty
                        ? null
                        : () {
                            setState(_model.clearHistory);
                            Navigator.pop(sheetContext);
                          },
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: entries.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('No calculations yet'),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: entries.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final entry = entries[index];
                            return ListTile(
                              key: Key('history_item_$index'),
                              title: Text(entry.expression,
                                  textAlign: TextAlign.right),
                              subtitle: Text('= ${entry.result}',
                                  textAlign: TextAlign.right),
                              onTap: () {
                                setState(() => _model.loadHistory(entry));
                                Navigator.pop(sheetContext);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hesabu'),
        centerTitle: true,
        actions: [
          IconButton(
            key: const Key('scientific_button'),
            tooltip: _scientific ? 'Hide scientific keys' : 'Scientific keys',
            icon: Icon(_scientific ? Icons.calculate : Icons.functions),
            onPressed: () => setState(() => _scientific = !_scientific),
          ),
          IconButton(
            key: const Key('history_button'),
            tooltip: 'History',
            icon: const Icon(Icons.history),
            onPressed: _showHistory,
          ),
          IconButton(
            key: const Key('theme_button'),
            tooltip: 'Toggle theme',
            icon: Icon(theme.brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () => widget.onToggleTheme(theme.brightness),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(flex: 3, child: _buildDisplay(theme)),
            if (_scientific)
              Expanded(
                flex: 3,
                child: _buildKeys(_scientificRows, theme, fontSize: 20),
              ),
            Expanded(flex: 5, child: _buildKeys(_basicRows, theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay(ThemeData theme) {
    final scheme = theme.colorScheme;
    final hasError = _model.error != null;
    final preview = _model.preview;
    final shownResult = hasError
        ? _model.error!
        : (_model.justEvaluated ? _model.result : preview);
    final resultColor = hasError
        ? scheme.error
        : (_model.justEvaluated
            ? scheme.onSurface
            : scheme.onSurface.withOpacity(0.55));

    return Container(
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SingleChildScrollView(
        reverse: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('angle_button'),
                onPressed: () => setState(_model.toggleDegrees),
                child: Text(_model.degrees ? 'DEG' : 'RAD'),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                _model.expression,
                key: const Key('expression'),
                maxLines: 1,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                shownResult.isEmpty ? ' ' : shownResult,
                key: const Key('result'),
                maxLines: 1,
                style: (hasError
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.displayMedium)
                    ?.copyWith(color: resultColor, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeys(List<List<_CalcKey>> rows, ThemeData theme,
      {double fontSize = 26}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final key in row) _buildKey(key, theme, fontSize),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKey(_CalcKey key, ThemeData theme, double fontSize) {
    final scheme = theme.colorScheme;
    Color background = scheme.surface;
    Color foreground = scheme.onSurface;
    switch (key.kind) {
      case _KeyKind.digit:
        background = scheme.onSurface.withOpacity(0.08);
        foreground = scheme.onSurface;
        break;
      case _KeyKind.operator:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
        break;
      case _KeyKind.function:
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
        break;
      case _KeyKind.action:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
        break;
      case _KeyKind.equals:
        background = scheme.primary;
        foreground = scheme.onPrimary;
        break;
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          key: Key('key_${key.value}'),
          style: ElevatedButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            elevation: 0,
            padding: EdgeInsets.zero,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: () => _press(key.value),
          child: key.icon != null
              ? Icon(key.icon, size: fontSize)
              : Text(
                  key.label ?? key.value,
                  style: TextStyle(
                      fontSize: fontSize, fontWeight: FontWeight.w600),
                ),
        ),
      ),
    );
  }
}
