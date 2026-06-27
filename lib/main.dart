import 'dart:io';
import 'package:dotenv/dotenv.dart';
import 'package:teledart/teledart.dart';
import 'package:teledart/telegram.dart';
import 'database/database.dart';
import 'handlers/message_handler.dart';
import 'utils/logger.dart';
import 'utils/rate_limiter.dart';

void main() async {
  final env = DotEnv()..load();

  final botToken = env['BOT_TOKEN'] ?? '';
  if (botToken.isEmpty) { stderr.writeln('❌ BOT_TOKEN жок!'); exit(1); }

  log.init(level: env['LOG_LEVEL'] ?? 'INFO');
  db.init(env['DB_PATH'] ?? 'data/bot.db');

  final rateLimiter = RateLimiter(
    maxRequests: int.tryParse(env['RATE_LIMIT_PER_MINUTE'] ?? '20') ?? 20,
  );

  final telegram = Telegram(botToken);
  final me = await telegram.getMe();
  log.info('Bot: @${me.username}');

  final teledart = TeleDart(botToken, Event(me.username!));
  MessageHandler(teledart: teledart, rateLimiter: rateLimiter).register();

  teledart.start();
  log.info('✅ Bot ishke kirdi!');

  ProcessSignal.sigint.watch().listen((_) {
    db.close();
    exit(0);
  });
}
