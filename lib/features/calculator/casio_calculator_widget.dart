
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class CasioCalculatorWidget extends StatefulWidget {
  const CasioCalculatorWidget({super.key});

  @override
  State<CasioCalculatorWidget> createState() => _CasioCalculatorWidgetState();
}

class _CasioCalculatorWidgetState extends State<CasioCalculatorWidget> {
  String _expression = '';
  String _result = '0';
  String _history = '';
  bool _isDeg = true; // DEG or RAD mode
  bool _isShift = false;
  bool _isAlpha = false;

  // Memory
  double _memory = 0.0;

  static const _btnRows = [
    // Row 1 — mode keys
    [
      {'label': 'SHIFT', 'type': 'mode'},
      {'label': 'ALPHA', 'type': 'mode'},
      {'label': 'MODE', 'type': 'mode'},
      {'label': 'ON', 'type': 'action', 'action': 'clear_all'},
    ],
    // Row 2
    [
      {'label': '√', 'type': 'func', 'action': 'sqrt('},
      {'label': 'x²', 'type': 'func', 'action': '^2'},
      {'label': 'xⁿ', 'type': 'func', 'action': '^'},
      {'label': 'log', 'type': 'func', 'action': 'log('},
      {'label': 'ln', 'type': 'func', 'action': 'ln('},
    ],
    // Row 3
    [
      {'label': '(', 'type': 'op'},
      {'label': ')', 'type': 'op'},
      {'label': ',', 'type': 'op'},
      {'label': 'M+', 'type': 'mem', 'action': 'mem_add'},
      {'label': 'M-', 'type': 'mem', 'action': 'mem_sub'},
    ],
    // Row 4 — trig
    [
      {'label': 'sin', 'type': 'func', 'action': 'sin('},
      {'label': 'cos', 'type': 'func', 'action': 'cos('},
      {'label': 'tan', 'type': 'func', 'action': 'tan('},
      {'label': 'MR', 'type': 'mem', 'action': 'mem_recall'},
      {'label': 'MC', 'type': 'mem', 'action': 'mem_clear'},
    ],
    // Row 5
    [
      {'label': '7', 'type': 'num'},
      {'label': '8', 'type': 'num'},
      {'label': '9', 'type': 'num'},
      {'label': 'DEL', 'type': 'action', 'action': 'del'},
      {'label': 'AC', 'type': 'action', 'action': 'clear_all'},
    ],
    // Row 6
    [
      {'label': '4', 'type': 'num'},
      {'label': '5', 'type': 'num'},
      {'label': '6', 'type': 'num'},
      {'label': '×', 'type': 'op', 'action': '*'},
      {'label': '÷', 'type': 'op', 'action': '/'},
    ],
    // Row 7
    [
      {'label': '1', 'type': 'num'},
      {'label': '2', 'type': 'num'},
      {'label': '3', 'type': 'num'},
      {'label': '+', 'type': 'op'},
      {'label': '-', 'type': 'op'},
    ],
    // Row 8
    [
      {'label': '0', 'type': 'num'},
      {'label': '.', 'type': 'num'},
      {'label': 'EXP', 'type': 'func', 'action': 'e10('},
      {'label': 'ANS', 'type': 'action', 'action': 'ans'},
      {'label': '=', 'type': 'equals'},
    ],
  ];

  // ── Logic ─────────────────────────────────────────────────────────────────

  void _onButton(Map btn) {
    final type = btn['type'] as String;
    final label = btn['label'] as String;
    final action = (btn['action'] as String?) ?? label;

    setState(() {
      switch (type) {
        case 'mode':
          if (label == 'SHIFT') {
            _isShift = !_isShift;
          } else if (label == 'ALPHA') {
            _isAlpha = !_isAlpha;
          } else if (label == 'MODE') {
            _isDeg = !_isDeg;
          } else if (label == 'ON') {
            _expression = '';
            _result = '0';
            _history = '';
            _isShift = false;
            _isAlpha = false;
          }
          break;

        case 'num':
          _expression += label;
          break;

        case 'op':
          _expression += action;
          break;

        case 'func':
          _expression += action;
          break;

        case 'action':
          switch (action) {
            case 'del':
              if (_expression.isNotEmpty) {
                _expression = _expression.substring(0, _expression.length - 1);
              }
              break;
            case 'clear_all':
              _expression = '';
              _result = '0';
              _history = '';
              break;
            case 'ans':
              _expression += _result;
              break;
          }
          break;

        case 'mem':
          final current = double.tryParse(_result) ?? 0;
          switch (action) {
            case 'mem_add':
              _memory += current;
              break;
            case 'mem_sub':
              _memory -= current;
              break;
            case 'mem_recall':
              _expression += _memory.toString();
              break;
            case 'mem_clear':
              _memory = 0;
              break;
          }
          break;

        case 'equals':
          _calculate();
          break;
      }
    });
  }

  void _calculate() {
    try {
      String expr = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('√', 'sqrt');

      // Handle degree/radian
      if (_isDeg) {
        expr = expr
            .replaceAll('sin(', 'sin(pi/180*')
            .replaceAll('cos(', 'cos(pi/180*')
            .replaceAll('tan(', 'tan(pi/180*');
      }

      final parser = Parser();
      final exp = parser.parse(expr);
      final context = ContextModel()
        ..bindVariableName('pi', Number(3.141592653589793))
        ..bindVariableName('e', Number(2.718281828459045));
      final evalResult = exp.evaluate(EvaluationType.REAL, context) as double;

      final resultStr = evalResult == evalResult.truncate()
          ? evalResult.toInt().toString()
          : evalResult.toStringAsPrecision(10).replaceAll(RegExp(r'0+$'), '');

      _history = _expression + ' =';
      _result = resultStr;
      _expression = resultStr;
    } catch (_) {
      _result = 'خطأ';
      _expression = '';
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildDisplay(),
          _buildButtonGrid(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1117),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'CASIO fx-991',
            style: TextStyle(
              color: Color(0xFF00D4FF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          Row(
            children: [
              _StatusIndicator('SHIFT', _isShift, const Color(0xFFFFD700)),
              const SizedBox(width: 6),
              _StatusIndicator('ALPHA', _isAlpha, const Color(0xFF00FF88)),
              const SizedBox(width: 6),
              _StatusIndicator(_isDeg ? 'DEG' : 'RAD', true, const Color(0xFF00D4FF)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFF0A1628),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // History
          Text(
            _history,
            style: const TextStyle(
              color: Color(0xFF4A9FBF),
              fontSize: 13,
              fontFamily: 'Cairo',
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Expression
          Text(
            _expression.isEmpty ? '0' : _expression,
            style: const TextStyle(
              color: Color(0xFF00FF88),
              fontSize: 18,
              fontFamily: 'monospace',
            ),
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          // Result
          Text(
            _result,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
            textAlign: TextAlign.right,
          ),
          // Memory indicator
          if (_memory != 0)
            Text(
              'M: $_memory',
              style: const TextStyle(color: Color(0xFFFFD700), fontSize: 11),
            ),
        ],
      ),
    );
  }

  Widget _buildButtonGrid() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: _btnRows.map((row) {
          return Row(
            children: row.map<Widget>((btn) {
              return Expanded(child: _CalcButton(btn: btn, onTap: () => _onButton(btn)));
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Calc Button ──────────────────────────────────────────────────────────

class _CalcButton extends StatelessWidget {
  final Map btn;
  final VoidCallback onTap;

  const _CalcButton({required this.btn, required this.onTap});

  Color get _bgColor {
    switch (btn['type']) {
      case 'equals':
        return const Color(0xFF0066CC);
      case 'action':
        return const Color(0xFF8B0000);
      case 'mode':
        return const Color(0xFF2D2D44);
      case 'func':
        return const Color(0xFF1A3A5C);
      case 'mem':
        return const Color(0xFF2A4A2A);
      default:
        return const Color(0xFF252535);
    }
  }

  Color get _textColor {
    switch (btn['type']) {
      case 'equals':
        return Colors.white;
      case 'action':
        return Colors.redAccent;
      case 'func':
        return const Color(0xFF00D4FF);
      case 'mem':
        return const Color(0xFF00FF88);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: Material(
        color: _bgColor,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          splashColor: Colors.white24,
          child: Container(
            height: 38,
            alignment: Alignment.center,
            child: Text(
              btn['label'] as String,
              style: TextStyle(
                color: _textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Status indicator ─────────────────────────────────────────────────────

class _StatusIndicator extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;

  const _StatusIndicator(this.label, this.active, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: active ? color.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: active ? color : Colors.white12, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? color : Colors.white24,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}