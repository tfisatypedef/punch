import 'dart:async';
import 'dart:math';

/// Retry policy for upstream 429 (rate limited) responses: exponential backoff
/// with jitter, capped at [maxAttempts] tries.
class Backoff {
  final int maxAttempts;
  final Duration initialDelay;
  final Duration maxDelay;
  final Random _random;

  Backoff({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(seconds: 5),
    Random? random,
  }) : _random = random ?? Random();

  /// Runs [action]; if it throws [RateLimitedException], waits with exponential
  /// backoff and retries up to [maxAttempts] total attempts.
  Future<T> withRetry<T>(Future<T> Function() action) async {
    var attempt = 0;
    var delay = initialDelay;
    while (true) {
      attempt++;
      try {
        return await action();
      } on RateLimitedException {
        if (attempt >= maxAttempts) rethrow;
        await Future<void>.delayed(delay);
        delay = _jittered(delay);
      }
    }
  }

  Duration _jittered(Duration base) {
    final next = min(base.inMilliseconds * 2, maxDelay.inMilliseconds);
    final jitter = _random.nextInt(max(1, (next * 0.25).round()));
    return Duration(milliseconds: next + jitter);
  }
}

/// Thrown when an upstream request is rate limited (HTTP 429).
class RateLimitedException implements Exception {
  final String url;
  const RateLimitedException(this.url);

  @override
  String toString() => 'RateLimitedException: upstream 429 for $url';
}
