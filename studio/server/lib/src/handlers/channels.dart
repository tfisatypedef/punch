import 'dart:async';

import 'package:shelf/shelf.dart';

import '../upstream/kick_re.dart';
import 'common.dart';

FutureOr<Response> Function(Request, String) channelsHandler(KickReClient kick) {
  return (Request request, String slug) async {
    try {
      if (slug.isEmpty) {
        return jsonResponse({'error': 'channel slug is required'}, status: 400);
      }
      final channel = await kick.fetchChannel(slug);
      return jsonResponse(channel.toJson());
    } catch (error) {
      return errorResponse(error);
    }
  };
}
