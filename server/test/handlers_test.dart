import 'dart:convert';

import 'package:punch_server/punch_server.dart';
import 'package:punch_server/src/backoff.dart';
import 'package:punch_server/src/config.dart';
import 'package:punch_server/src/upstream/fetch.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

const _feedJson = '''
{
  "data": {
    "livestreams": [
      {
        "id": "019fd2ca-e888-7275-8541-abad717f352f",
        "title": "MASSIVE 15 POINT...wait",
        "viewer_count": 3310,
        "thumbnail": {"src": "https://images.kick.com/t.webp"},
        "start_time": "2026-08-05T16:39:01Z",
        "channel": {"id": 1772249, "slug": "destiny", "profile_pic": "https://files.kick.com/p.webp", "username": "Destiny"},
        "category": {"id": 343, "name": "Factorio", "slug": "factorio"},
        "language": "en",
        "is_mature": false,
        "tags": []
      }
    ],
    "pagination": {"next_cursor": "eyJvIjoiNSJ9"}
  },
  "message": ""
}
''';

const _categoriesJson = '''
[
  {"id": 15, "name": "Just Chatting", "slug": "just-chatting", "viewers": 209926,
   "banner": {"src": "https://img/b.webp"}},
  {"id": 2, "name": "IRL", "slug": "irl", "viewers": 120000}
]
''';

const _channelJson = '''
{
  "id": 1772249, "slug": "destiny", "is_banned": false, "verified": true,
  "followers_count": 1141876,
  "playback_url": "https://fa7.m3u8?token=abc",
  "user": {"id": 1823122, "username": "Destiny", "profile_pic": "p"},
  "chatroom": {"id": 42},
  "livestream": {"id": 120795008, "session_title": "MASSIVE 15 POINT...wait", "viewer_count": 3310}
}
''';

class _FakeFetcher implements Fetcher {
  final Map<String, String> responses;
  final int status;
  final List<Uri> requested = [];

  _FakeFetcher(this.responses, {this.status = 200});

  @override
  Future<FetchResponse> get(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    requested.add(uri);
    for (final entry in responses.entries) {
      if (uri.path.startsWith(entry.key)) {
        return FetchResponse(status, entry.value);
      }
    }
    return const FetchResponse(404, '{"error":"missing fixture"}');
  }
}

void main() {
  late _FakeFetcher fetcher;
  late Handler handler;

  setUp(() {
    fetcher = _FakeFetcher({
      '/api/v1/categories/top': _categoriesJson,
      '/api/v1/livestreams': _feedJson,
      '/api/v2/channels/': _channelJson,
    });
    handler = createHandler(
      fetcher: fetcher,
      config: const Config(),
    );
  });

  Future<Response> call(String path) async =>
      await handler(Request('GET', Uri.parse('http://localhost$path')));

  Future<Map<String, dynamic>> jsonBody(Response r) async =>
      jsonDecode(await r.readAsString()) as Map<String, dynamic>;

  test('GET /healthz returns ok', () async {
    final r = await call('/healthz');
    expect(r.statusCode, 200);
    expect((await jsonBody(r))['status'], 'ok');
  });

  test('GET /v1/categories normalizes top categories', () async {
    final r = await call('/v1/categories');
    expect(r.statusCode, 200);
    final body = await r.readAsString();
    final list = jsonDecode(body) as List;
    expect(list, hasLength(2));
    expect(list.first['name'], 'Just Chatting');
    expect(list.first['viewers'], 209926);
    expect(list.first['banner_url'], 'https://img/b.webp');
  });

  test('GET /v1/livestreams normalizes the feed', () async {
    final r = await call('/v1/livestreams?limit=1');
    expect(r.statusCode, 200);
    final body = await jsonBody(r);
    final streams = body['livestreams'] as List;
    expect(streams, hasLength(1));
    final s = streams.first as Map<String, dynamic>;
    expect(s['streamer'], 'Destiny');
    expect(s['streamer_slug'], 'destiny');
    expect(s['category'], 'Factorio');
    expect(s['viewer_count'], 3310);
  });

  test('GET /v1/livestreams sends the featured sort upstream', () async {
    await call('/v1/livestreams?limit=7');
    final uri = fetcher.requested.singleWhere((u) => u.path == '/api/v1/livestreams');
    expect(uri.queryParameters['sort'], 'featured');
    expect(uri.queryParameters['limit'], '7');
  });

  test('GET /v1/channels/:slug returns playback_url', () async {
    final r = await call('/v1/channels/destiny');
    expect(r.statusCode, 200);
    final body = await jsonBody(r);
    expect(body['slug'], 'destiny');
    expect(body['playback_url'], startsWith('https://fa7.m3u8'));
    expect(body['is_live'], isTrue);
    expect((body['livestream'] as Map)['title'], 'MASSIVE 15 POINT...wait');
  });

  test('unknown route returns 404', () async {
    final r = await call('/nope');
    expect(r.statusCode, 404);
  });

  test('responses carry CORS headers', () async {
    final r = await call('/healthz');
    expect(r.headers['access-control-allow-origin'], '*');
  });

  test('OPTIONS preflight is allowed', () async {
    final r = await handler(Request('OPTIONS', Uri.parse('http://localhost/v1/livestreams')));
    expect(r.statusCode, 200);
    expect(r.headers['access-control-allow-methods'], contains('GET'));
  });

  test('caches the upstream call across requests', () async {
    await call('/v1/livestreams?limit=5');
    await call('/v1/livestreams?limit=5');
    final hits = fetcher.requested
        .where((u) => u.path == '/api/v1/livestreams')
        .length;
    expect(hits, 1);
  });

  test('upstream failure maps to 502', () async {
    final failing = _FakeFetcher({});
    final h = createHandler(fetcher: failing, config: const Config());
    final r = await h(Request('GET', Uri.parse('http://localhost/v1/categories')));
    expect(r.statusCode, 502);
  });

  test('upstream 429 maps to 429 after retries are exhausted', () async {
    final rateLimited = _FakeFetcher({
      '/api/v1/categories/top': '{"error":"too many requests"}',
    }, status: 429);
    final h = createHandler(
      fetcher: rateLimited,
      config: const Config(),
      backoff: Backoff(
        maxAttempts: 2,
        initialDelay: const Duration(milliseconds: 1),
      ),
    );
    final r = await h(Request('GET', Uri.parse('http://localhost/v1/categories')));
    expect(r.statusCode, 429);
    final body = await r.readAsString();
    expect(body, contains('rate limited'));
  });
}
