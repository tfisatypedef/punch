import 'dart:convert';

import 'package:punch_shared/shared.dart';

import '../backoff.dart';
import '../cache.dart';
import '../config.dart';
import 'fetch.dart';

/// Client for Kick's reverse-engineered endpoints. All request/response shapes
/// were captured against the live site (2026-08-05); see server/README.md.
/// Nothing here is authenticated.
class KickReClient {
  final Fetcher fetcher;
  final TtlCache cache;
  final Backoff backoff;
  final Config config;

  static const _base = 'https://kick.com';
  static const _webBase = 'https://web.kick.com';

  KickReClient({
    required this.fetcher,
    required this.cache,
    required this.backoff,
    required this.config,
  });

  static const browserHeaders = {
    'Accept': 'application/json',
    'Accept-Language': 'en-US,en;q=0.9',
    'x-app-platform': 'web',
    'Origin': 'https://kick.com',
    'Referer': 'https://kick.com',
  };

  /// Top categories with live viewer counts.
  /// `https://kick.com/api/v1/categories/top` (works unauthenticated).
  Future<List<CategoryDto>> fetchTopCategories() async {
    final uri = Uri.parse('$_base/api/v1/categories/top');
    final body = await _cachedGet(
      uri,
      ttl: config.categoryCacheTtl,
    );
    final list = _decodeList(body, uri);
    return list
        .whereType<Map<String, dynamic>>()
        .map(CategoryDto.fromTopJson)
        .toList();
  }

  /// Flat top-level categories (Games, IRL, ...).
  /// `https://kick.com/api/v1/categories` (works unauthenticated).
  Future<List<CategoryDto>> fetchFlatCategories() async {
    final uri = Uri.parse('$_base/api/v1/categories');
    final body = await _cachedGet(uri, ttl: config.categoryCacheTtl);
    final list = _decodeList(body, uri);
    return list
        .whereType<Map<String, dynamic>>()
        .map(CategoryDto.fromFlatJson)
        .toList();
  }

  /// The home/browse live grid.
  /// `https://web.kick.com/api/v1/livestreams?limit=N&sort=featured`.
  /// Note: the `featured` sort is the only one reachable without a session;
  /// cursor pagination is ignored upstream, so limit caps the page size.
  Future<List<StreamDto>> fetchLiveStreams({int limit = 24}) async {
    final uri = Uri.parse('$_webBase/api/v1/livestreams').replace(
      queryParameters: {'limit': '$limit', 'sort': 'featured'},
    );
    final body = await _cachedGet(uri, ttl: config.livestreamCacheTtl);
    final json = _decodeObject(body, uri);
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw KickResponseException(uri, 'missing data object');
    }
    final livestreams = data['livestreams'];
    if (livestreams is! List) {
      throw KickResponseException(uri, 'missing livestreams list');
    }
    return livestreams
        .whereType<Map<String, dynamic>>()
        .map(StreamDto.fromFeedJson)
        .toList();
  }

  /// A channel with its HLS playback URL and current livestream.
  /// `https://kick.com/api/v2/channels/:slug` (works unauthenticated).
  Future<ChannelDto> fetchChannel(String slug) async {
    final uri = Uri.parse('$_base/api/v2/channels/${Uri.encodeComponent(slug)}');
    final body = await _cachedGet(uri, ttl: config.channelCacheTtl);
    final json = _decodeObject(body, uri);
    return ChannelDto.fromJson(json);
  }

  Future<String> _cachedGet(Uri uri, {required Duration ttl}) {
    final key = 'GET ${uri.toString()}';
    return cache.getOrLoad(
      key,
      ttl: ttl,
      loader: () => backoff.withRetry(() async {
        final response = await fetcher.get(uri, headers: browserHeaders);
        if (response.status == 429) {
          throw const RateLimitedException('upstream 429');
        }
        if (!response.ok) {
          throw KickResponseException(uri, 'HTTP ${response.status}');
        }
        return response.body;
      }),
    );
  }

  static List<dynamic> _decodeList(String body, Uri uri) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw KickResponseException(uri, 'expected a JSON list');
    }
    return decoded;
  }

  static Map<String, dynamic> _decodeObject(String body, Uri uri) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw KickResponseException(uri, 'expected a JSON object');
    }
    return decoded;
  }
}

/// Thrown when an upstream Kick response is missing or malformed.
class KickResponseException implements Exception {
  final Uri uri;
  final String reason;

  KickResponseException(this.uri, this.reason);

  @override
  String toString() => 'KickResponseException: $reason for $uri';
}
