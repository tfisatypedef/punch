/// Cache backend interface. Swappable so a shared Redis store can be dropped in
/// later when the server is scaled horizontally.
abstract interface class CacheStore {
  Future<String?> get(String key);

  Future<void> set(String key, String value, {Duration? ttl});

  Future<void> delete(String key);
}

/// Simple in-memory TTL cache with a single-flight guard so a cache miss only
/// triggers one upstream call even under heavy concurrent load.
class TtlCache implements CacheStore {
  final Duration defaultTtl;
  final Map<String, _Entry> _entries = {};
  final Map<String, Future<String>> _inFlight = {};

  TtlCache({this.defaultTtl = const Duration(seconds: 15)});

  @override
  Future<String?> get(String key) async {
    final entry = _entries[key];
    if (entry == null) return null;
    if (entry.expiresAt.isBefore(DateTime.now())) {
      _entries.remove(key);
      return null;
    }
    return entry.value;
  }

  @override
  Future<void> set(String key, String value, {Duration? ttl}) async {
    _entries[key] = _Entry(value, DateTime.now().add(ttl ?? defaultTtl));
    _inFlight.remove(key);
  }

  @override
  Future<void> delete(String key) async {
    _entries.remove(key);
    _inFlight.remove(key);
  }

  /// Returns the cached value, or computes it via [loader] and stores it.
  /// Concurrent callers for the same [key] share the same in-flight load.
  Future<String> getOrLoad(
    String key, {
    Duration? ttl,
    required Future<String> Function() loader,
  }) async {
    final cached = await get(key);
    if (cached != null) return cached;

    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = loader().then((value) async {
      await set(key, value, ttl: ttl);
      return value;
    });
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  int get length => _entries.length;

  void clear() {
    _entries.clear();
    _inFlight.clear();
  }
}

class _Entry {
  final String value;
  final DateTime expiresAt;

  _Entry(this.value, this.expiresAt);
}
