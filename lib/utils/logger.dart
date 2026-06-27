import 'dart:io';

enum LogLevel { debug, info, warning, error }

class AppLogger {
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;
  AppLogger._internal();

  LogLevel _level = LogLevel.info;

  void init({String level = 'INFO'}) {
    switch (level.toUpperCase()) {
      case 'DEBUG': _level = LogLevel.debug; break;
      case 'WARNING': _level = LogLevel.warning; break;
      case 'ERROR': _level = LogLevel.error; break;
      default: _level = LogLevel.info;
    }
  }

  void _log(LogLevel level, String message) {
    if (level.index < _level.index) return;
    final now = DateTime.now().toIso8601String();
    final lvl = level.name.toUpperCase().padRight(7);
    stderr.writeln('$now | $lvl | $message');
  }

  void debug(String msg) => _log(LogLevel.debug, msg);
  void info(String msg) => _log(LogLevel.info, msg);
  void warning(String msg) => _log(LogLevel.warning, msg);
  void error(String msg) => _log(LogLevel.error, msg);
}

final log = AppLogger();
