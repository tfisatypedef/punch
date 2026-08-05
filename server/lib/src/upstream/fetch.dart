import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Result of an upstream HTTP fetch.
class FetchResponse {
  final int status;
  final String body;

  const FetchResponse(this.status, this.body);

  bool get ok => status >= 200 && status < 300;

  Map<String, dynamic> get jsonBody =>
      jsonDecode(body) as Map<String, dynamic>;
}

/// HTTP client abstraction for upstream Kick calls. Isolated in one module so
/// the curl-based implementation can be swapped for a headless-browser scraper
/// later if Cloudflare hardens.
abstract interface class Fetcher {
  Future<FetchResponse> get(
    Uri uri, {
    Map<String, String> headers = const {},
  });
}

/// Uses the system `curl` binary with a realistic Chrome user agent and
/// browser-like headers to dodge Cloudflare TLS fingerprinting (Dart's own
/// http stack is more likely to be blocked).
class CurlFetcher implements Fetcher {
  final String curlPath;
  final String userAgent;
  final Duration timeout;
  final _Semaphore _semaphore;
  int _nextTemp = 0;

  CurlFetcher({
    required this.userAgent,
    this.curlPath = 'curl',
    this.timeout = const Duration(seconds: 20),
    int maxConcurrent = 4,
  }) : _semaphore = _Semaphore(maxConcurrent);

  @override
  Future<FetchResponse> get(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    return _withConcurrencyLimit(() => _get(uri, headers));
  }

  Future<FetchResponse> _get(Uri uri, Map<String, String> headers) async {
    final bodyFile = File(
      '${Directory.systemTemp.path}/punch_${pid}_${_nextTemp++}.tmp',
    );
    try {
      final args = <String>[
        '-sL',
        '--compressed',
        '--max-time',
        '${timeout.inSeconds}',
        '-A',
        userAgent,
        '-o',
        bodyFile.path,
        '-w',
        '%{http_code}',
      ];
      for (final entry in headers.entries) {
        args.addAll(['-H', '${entry.key}: ${entry.value}']);
      }
      args.add(uri.toString());

      final result = await Process.run(curlPath, args);
      if (result.exitCode != 0) {
        throw CurlException(uri, result.exitCode, result.stderr as String?);
      }
      final status = int.tryParse((result.stdout as String).trim()) ?? 0;
      final body = bodyFile.existsSync() ? await bodyFile.readAsString() : '';
      return FetchResponse(status, body);
    } finally {
      if (bodyFile.existsSync()) await bodyFile.delete();
    }
  }

  Future<T> _withConcurrencyLimit<T>(Future<T> Function() action) async {
    await _semaphore.acquire();
    try {
      return await action();
    } finally {
      _semaphore.release();
    }
  }
}

class CurlException implements Exception {
  final Uri uri;
  final int exitCode;
  final String? stderr;

  CurlException(this.uri, this.exitCode, this.stderr);

  @override
  String toString() =>
      'CurlException: curl exited $exitCode for $uri${stderr == null ? '' : ': $stderr'}';
}

/// Minimal async semaphore guarding upstream concurrency.
class _Semaphore {
  final int _permits;
  int _acquired = 0;
  final List<Completer<void>> _waiters = [];

  _Semaphore(this._permits);

  Future<void> acquire() async {
    if (_acquired < _permits) {
      _acquired++;
      return;
    }
    final completer = Completer<void>();
    _waiters.add(completer);
    await completer.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete();
    } else {
      _acquired--;
    }
  }
}
