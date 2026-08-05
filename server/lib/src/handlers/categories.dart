import 'package:shelf/shelf.dart';

import '../upstream/kick_re.dart';
import 'common.dart';

Handler categoriesHandler(KickReClient kick) {
  return (Request request) async {
    try {
      final scope = request.url.queryParameters['scope'];
      if (scope == 'flat') {
        final categories = await kick.fetchFlatCategories();
        return jsonResponse(
          categories.map((c) => c.toJson()).toList(),
        );
      }
      final categories = await kick.fetchTopCategories();
      return jsonResponse(
        categories.map((c) => c.toJson()).toList(),
      );
    } catch (error) {
      return errorResponse(error);
    }
  };
}
