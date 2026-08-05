import 'dart:io';

import 'package:punch_server/punch_server.dart';
import 'package:punch_server/src/config.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final config = Config.fromEnvironment();
  final handler = createHandler(fetcher: curlFetcher(config), config: config);

  final server = await shelf_io.serve(handler, config.host, config.port);
  stdout.writeln('punch-server listening on http://${config.host}:${config.port}');
  stdout.writeln('  healthz:  /healthz');
  stdout.writeln('  categories: /v1/categories');
  stdout.writeln('  livestreams: /v1/livestreams');
  stdout.writeln('  channel:   /v1/channels/<slug>');

  ProcessSignal.sigint.watch().listen((_) async {
    stdout.writeln('\nshutting down');
    await server.close(force: true);
    exit(0);
  });
}
