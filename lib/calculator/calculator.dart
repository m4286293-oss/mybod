import 'word_parser.dart';

class CalculatorException implements Exception {
  final String message;
  CalculatorException(this.message);
}

class CalculatorResult {
  final double value;
  final String formatted;
  CalculatorResult({required this.value, required this.formatted});
}

class Calculator {
  static int _pos = 0;
  static String _expr = '';

  static CalculatorResult evaluate(String input) {
    String text = input.trim();

    if (WordParser.isWordExpression(text)) {
      final parsed = WordParser.parse(text);
      if (parsed == null) throw CalculatorException('❌ Сөздөрдү туура жаза алган жокмун.\nМисалы: эки плюс үч');
      text = parsed;
    }

    text = text.replaceAll(' ', '').replaceAll(',', '.').replaceAll('×', '*').replaceAll('÷', '/');

    if (!RegExp(r'^[\d\.\+\-\*\/\(\)]+$').hasMatch(text)) {
      throw CalculatorException('❌ Туура эмес символдор бар.');
    }

    final result = _parse(text);

    if (result.isInfinite || result.isNaN) {
      throw CalculatorException('❌ Нөлгө бөлүүгө болбойт!');
    }

    final formatted = _format(result);
    final pretty = text.replaceAll('+', ' + ').replaceAll('-', ' - ')
        .replaceAll('*', ' × ').replaceAll('/', ' ÷ ');

    return CalculatorResult(value: result, formatted: '$pretty = $formatted');
  }

  static double _parse(String expression) {
    _expr = expression;
    _pos = 0;
    final result = _parseAddSub();
    if (_pos != _expr.length) throw CalculatorException('❌ Туура эмес туюнтма.');
    return result;
  }

  static double _parseAddSub() {
    double left = _parseMulDiv();
    while (_pos < _expr.length && (_expr[_pos] == '+' || _expr[_pos] == '-')) {
      final op = _expr[_pos++];
      final right = _parseMulDiv();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  static double _parseMulDiv() {
    double left = _parseUnary();
    while (_pos < _expr.length && (_expr[_pos] == '*' || _expr[_pos] == '/')) {
      final op = _expr[_pos++];
      final right = _parseUnary();
      if (op == '/') {
        if (right == 0) throw CalculatorException('❌ Нөлгө бөлүүгө болбойт!');
        left = left / right;
      } else {
        left = left * right;
      }
    }
    return left;
  }

  static double _parseUnary() {
    if (_pos < _expr.length && _expr[_pos] == '-') { _pos++; return -_parsePrimary(); }
    if (_pos < _expr.length && _expr[_pos] == '+') { _pos++; return _parsePrimary(); }
    return _parsePrimary();
  }

  static double _parsePrimary() {
    if (_pos < _expr.length && _expr[_pos] == '(') {
      _pos++;
      final result = _parseAddSub();
      if (_pos >= _expr.length || _expr[_pos] != ')') throw CalculatorException('❌ Жабылбаган кашаа.');
      _pos++;
      return result;
    }
    final start = _pos;
    while (_pos < _expr.length && RegExp(r'[\d\.]').hasMatch(_expr[_pos])) _pos++;
    if (_pos == start) throw CalculatorException('❌ Сан күтүлгөн жерде ката табылды.');
    return double.tryParse(_expr.substring(start, _pos)) ?? (throw CalculatorException('❌ Туура эмес сан.'));
  }

  static String _format(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) return value.toInt().toString();
    return value.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
}
