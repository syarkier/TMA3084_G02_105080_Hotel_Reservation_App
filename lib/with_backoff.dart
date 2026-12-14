import 'ai_service.dart';

/// Runs [task]. If it hits the rate limit, waits and tries again,
/// doubling the wait each time (1 s, 2 s, 4 s), up to [retries] times.
Future<T> withBackoff<T>(
  Future<T> Function() task, {
  int retries = 3,
  Duration initialDelay = const Duration(seconds: 1),
}) async {
  var delay = initialDelay;
  for (var attempt = 0;; attempt++) {
    try {
      return await task();
    } on RateLimitException {
      if (attempt >= retries) rethrow;
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}
