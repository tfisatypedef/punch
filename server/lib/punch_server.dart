import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'src/backoff.dart';
import 'src/cache.dart';
import 'src/config.dart';
import 'src/handlers/categories.dart';
import 'src/handlers/channels.dart';
import 'src/handlers/health.dart';
import 'src/handlers/livestreams.dart';
import 'src/upstream/fetch.dart';
import 'src/upstream/kick_re.dart';

/// Builds the shelf handler for the Punch proxy.
Handler createHandler({
  required Fetcher fetcher,
  Config? config,
  TtlCache? cache,
  Backoff? backoff,
}) {
  final cfg = config ?? const Config();
  final store = cache ?? TtlCache();
  final kick = KickReClient(
    fetcher: fetcher,
    cache: store,
    backoff: backoff ?? Backoff(),
    config: cfg,
  );

  final router = Router()
    ..get('/healthz', healthHandler)
    ..get('/v1/categories', categoriesHandler(kick))
    ..get('/v1/livestreams', livestreamsHandler(kick))
    ..get('/v1/channels/<slug>', channelsHandler(kick))
    ..get('/<ignored|.*>', (Request request) => _notFound(request));

  final pipeline = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addHandler(router.call);

  return pipeline;
}

/// Creates a [CurlFetcher] from [config] (used by the standalone server).
CurlFetcher curlFetcher(Config config) {
  return CurlFetcher(
    curlPath: config.curlPath,
    userAgent: config.userAgent,
    maxConcurrent: config.maxConcurrentUpstream,
  );
}

Middleware corsMiddleware() {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers':
        'Content-Type, Accept, x-app-platform, Authorization',
    'Access-Control-Max-Age': '86400',
  };
  return (Handler inner) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }
      final response = await inner(request);
      return response.change(headers: corsHeaders);
    };
  };
}

Response _notFound(Request request) {
  return Response.notFound('{"error":"not found"}');
}
