class WordParser {
  static const Map<String, double> _numbers = {
    'нол': 0, 'ноль': 0, 'бир': 1, 'эки': 2, 'үч': 3,
    'төрт': 4, 'беш': 5, 'алты': 6, 'жети': 7, 'сегиз': 8,
    'тогуз': 9, 'он': 10, 'жыйырма': 20, 'отуз': 30,
    'кырк': 40, 'элүү': 50, 'жүз': 100, 'миң': 1000,
  };

  static const Map<String, String> _operators = {
    'плюс': '+', 'кош': '+', 'минус': '-', 'кем': '-',
    'жолу': '*', 'көбөйтүү': '*', 'бөлүү': '/', 'бөл': '/',
  };

  static bool isWordExpression(String text) {
    final lower = text.toLowerCase();
    return _operators.keys.any((op) => lower.contains(op)) &&
        _numbers.keys.any((n) => lower.contains(n));
  }

  static String? parse(String text) {
    final words = text.toLowerCase().trim().split(RegExp(r'\s+'));
    final tokens = <String>[];
    for (final word in words) {
      if (_numbers.containsKey(word)) {
        final n = _numbers[word]!;
        tokens.add(n == n.truncateToDouble() ? n.toInt().toString() : n.toString());
      } else if (_operators.containsKey(word)) {
        tokens.add(_operators[word]!);
      } else {
        return null;
      }
    }
    return tokens.isEmpty ? null : tokens.join('');
  }
}
