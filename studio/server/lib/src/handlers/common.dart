import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../backoff.dart';

/// JSON response with a CORS-friendly content type.
Response jsonResponse(Object body, {int status = 200}) {
  return Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Maps upstream/client exceptions to HTTP responses.
Response errorResponse(Object error) {
  return switch (error) {
    RateLimitedException() => jsonResponse(
        {'error': 'rate limited by upstream; retry later'},
        status: 429,
      ),
    _ => jsonResponse(
        {'error': error.toString()},
        status: 502,
      ),
  };
}
