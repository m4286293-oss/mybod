
import 'package:teledart/teledart.dart';
import 'package:teledart/model.dart';
import '../calculator/calculator.dart';
import '../database/database.dart';
import '../utils/logger.dart';
import '../utils/rate_limiter.dart';

class MessageHandler {
  final TeleDart teledart;
  final RateLimiter rateLimiter;

  MessageHandler({required this.teledart, required this.rateLimiter});

  void register() {
    teledart.onCommand('start').listen(_onStart);
    teledart.onCommand('help').listen(_onHelp);
    teledart.onCommand('history').listen(_onHistory);
    teledart.onCommand('clear').listen(_onClear);
    teledart.onMessage().listen(_onMessage);
    log.info('Handlers registered');
  }

  void _onStart(Message msg) {
    final name = msg.chat.firstName ?? 'Колдонуучу';
    teledart.sendMessage(msg.chat.id,
      '👋 Салам, $name!\n\n'
      '🧮 Мен калькулятор ботумун.\n\n'
      '📌 Мисалдар:\n'
      '• 5 + 3\n'
      '• 2 + 3 * 4\n'
      '• (5 + 3) / 2\n'
      '• эки плюс үч\n\n'
      '/help — жардам',
    );
  }

  void _onHelp(Message msg) {
    teledart.sendMessage(msg.chat.id,
      '📖 Жардам\n\n'
      '🔢 Амалдар:\n'
      '• Кошуу: 5 + 3 → 8\n'
      '• Кемитүү: 10 - 4 → 6\n'
      '• Көбөйтүү: 6 * 7 → 42\n'
      '• Бөлүү: 15 / 3 → 5\n\n'
      '📐 Татаал:\n'
      '• 2 + 3 * 4 → 14\n'
      '• (2 + 3) * 4 → 20\n\n'
      '🗣 Кыргызча:\n'
      '• эки плюс үч → 5\n'
      '• он минус беш → 5\n\n'
      '📋 Командалар:\n'
      '/history — тарых\n'
      '/clear — тарыхты тазалоо',
    );
  }

  void _onHistory(Message msg) {
    final records = db.getHistory(msg.chat.id);
    if (records.isEmpty) {
      teledart.sendMessage(msg.chat.id, '📭 Тарых бош.');
      return;
    }
    final buf = StringBuffer('📋 Акыркы эсептөөлөр:\n\n');
    for (var i = 0; i < records.length; i++) {
      buf.writeln('${i + 1}. ${records[i]['expression']} = ${records[i]['result']}');
    }
    teledart.sendMessage(msg.chat.id, buf.toString());
  }

  void _onClear(Message msg) {
    db.clearHistory(msg.chat.id);
    teledart.sendMessage(msg.chat.id, '🗑 Тарыхың тазаланды!');
  }

  void _onMessage(Message msg) {
    final text = msg.text;
    if (text == null || text.startsWith('/')) return;

    final userId = msg.chat.id;
    if (!rateLimiter.isAllowed(userId)) {
      final s = rateLimiter.secondsUntilReset(userId);
      teledart.sendMessage(userId, '⏳ Өтө көп билдирүү! $s секунддан кийин кайра жибер.');
      return;
    }

    try {
      final result = Calculator.evaluate(text);
      db.save(
        userId: userId,
        username: msg.chat.username ?? msg.chat.firstName ?? 'Unknown',
        expression: text,
        result: result.formatted,
      );
      teledart.sendMessage(userId, '🧮 ${result.formatted}');
    } on CalculatorException catch (e) {
      teledart.sendMessage(userId, e.message);
    } catch (e) {
      log.error('Unexpected: $e');
      teledart.sendMessage(userId, '⚠️ Күтүлбөгөн ката болду.');
    }
  }
}