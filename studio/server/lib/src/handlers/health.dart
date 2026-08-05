import 'package:shelf/shelf.dart';

import 'common.dart';

Response healthHandler(Request request) {
  return jsonResponse({
    'status': 'ok',
    'service': 'punch-server',
    'time': DateTime.now().toUtc().toIso8601String(),
  });
}
