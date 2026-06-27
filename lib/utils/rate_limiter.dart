import 'logger.dart';

class RateLimiter {
  final int maxRequests;
  final Duration window;
  final Map<int, List<DateTime>> _requests = {};

  RateLimiter({this.maxRequests = 20, this.window = const Duration(minutes: 1)});

  bool isAllowed(int userId) {
    final now = DateTime.now();
    final reqs = _requests[userId] ?? [];
    reqs.removeWhere((t) => now.difference(t) > window);
    _requests[userId] = reqs;
    if (reqs.length >= maxRequests) {
      log.warning('Rate limit: userId=$userId');
      return false;
    }
    reqs.add(now);
    return true;
  }

  int secondsUntilReset(int userId) {
    final reqs = _requests[userId];
    if (reqs == null || reqs.isEmpty) return 0;
    final reset = reqs.first.add(window);
    final remaining = reset.difference(DateTime.now()).inSeconds;
    return remaining > 0 ? remaining : 0;
  }
}
