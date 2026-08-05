import 'package:punch_server/src/backoff.dart';
import 'package:test/test.dart';

void main() {
  group('Backoff', () {
    test('retries on 429 then succeeds', () async {
      final backoff = Backoff(
        maxAttempts: 3,
        initialDelay: const Duration(milliseconds: 1),
      );
      var calls = 0;
      final result = await backoff.withRetry(() async {
        calls++;
        if (calls < 3) throw const RateLimitedException('url');
        return 'ok';
      });
      expect(result, 'ok');
      expect(calls, 3);
    });

    test('gives up after maxAttempts', () async {
      final backoff = Backoff(
        maxAttempts: 2,
        initialDelay: const Duration(milliseconds: 1),
      );
      var calls = 0;
      await expectLater(
        backoff.withRetry(() async {
          calls++;
          throw const RateLimitedException('url');
        }),
        throwsA(isA<RateLimitedException>()),
      );
      expect(calls, 2);
    });

    test('does not retry non-rate-limited errors', () async {
      final backoff = Backoff(
        maxAttempts: 3,
        initialDelay: const Duration(milliseconds: 1),
      );
      var calls = 0;
      await expectLater(
        backoff.withRetry(() async {
          calls++;
          throw StateError('boom');
        }),
        throwsA(isA<StateError>()),
      );
      expect(calls, 1);
    });

    test('succeeds on the first attempt', () async {
      final backoff = Backoff();
      final result = await backoff.withRetry(() async => 'done');
      expect(result, 'done');
    });
  });
}
