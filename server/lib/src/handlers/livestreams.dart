import 'package:shelf/shelf.dart';

import '../upstream/kick_re.dart';
import 'common.dart';

Handler livestreamsHandler(KickReClient kick) {
  return (Request request) async {
    try {
      final limitParam = request.url.queryParameters['limit'];
      final limit = int.tryParse(limitParam ?? '') ?? 24;
      final capped = limit.clamp(1, 100);
      final streams = await kick.fetchLiveStreams(limit: capped);
      return jsonResponse({
        'livestreams': streams.map((s) => s.toJson()).toList(),
        'pagination': {'limit': capped},
      });
    } catch (error) {
      return errorResponse(error);
    }
  };
}
