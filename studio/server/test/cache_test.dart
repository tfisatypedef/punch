import 'package:punch_server/src/cache.dart';
import 'package:test/test.dart';

void main() {
  group('TtlCache', () {
    test('stores and returns a value', () async {
      final cache = TtlCache();
      await cache.set('k', 'v');
      expect(await cache.get('k'), 'v');
    });

    test('expires after ttl', () async {
      final cache = TtlCache();
      await cache.set('k', 'v', ttl: const Duration(milliseconds: 20));
      expect(await cache.get('k'), 'v');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(await cache.get('k'), isNull);
    });

    test('getOrLoad loads and caches', () async {
      final cache = TtlCache();
      var loads = 0;
      final value = await cache.getOrLoad('k', loader: () async {
        loads++;
        return 'loaded';
      });
      expect(value, 'loaded');
      final again = await cache.getOrLoad('k', loader: () async {
        loads++;
        return 'loaded-again';
      });
      expect(again, 'loaded');
      expect(loads, 1);
    });

    test('getOrLoad shares a single in-flight load', () async {
      final cache = TtlCache();
      var loads = 0;
      Future<String> loader() async {
        loads++;
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return 'x';
      }

      final results = await Future.wait([
        cache.getOrLoad('k', loader: loader),
        cache.getOrLoad('k', loader: loader),
        cache.getOrLoad('k', loader: loader),
      ]);
      expect(results, ['x', 'x', 'x']);
      expect(loads, 1);
    });

    test('delete removes the entry', () async {
      final cache = TtlCache();
      await cache.set('k', 'v');
      await cache.delete('k');
      expect(await cache.get('k'), isNull);
    });
  });
}
