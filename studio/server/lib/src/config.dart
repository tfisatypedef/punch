import 'dart:io';

/// Server configuration, sourced from environment variables with sane defaults.
class Config {
  final int port;
  final String host;
  final String curlPath;
  final Duration livestreamCacheTtl;
  final Duration channelCacheTtl;
  final Duration categoryCacheTtl;
  final int maxConcurrentUpstream;
  final String userAgent;

  const Config({
    this.port = 8081,
    this.host = '0.0.0.0',
    this.curlPath = 'curl',
    this.livestreamCacheTtl = const Duration(seconds: 15),
    this.channelCacheTtl = const Duration(seconds: 15),
    this.categoryCacheTtl = const Duration(seconds: 60),
    this.maxConcurrentUpstream = 4,
    this.userAgent =
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
  });

  factory Config.fromEnvironment() {
    int intEnv(String name, int fallback) {
      final value = Platform.environment[name];
      if (value == null || value.isEmpty) return fallback;
      return int.tryParse(value) ?? fallback;
    }

    return Config(
      port: intEnv('PORT', 8081),
      host: Platform.environment['HOST'] ?? '0.0.0.0',
      curlPath: Platform.environment['CURL_PATH'] ?? 'curl',
      livestreamCacheTtl:
          Duration(seconds: intEnv('LIVESTREAM_CACHE_TTL_SECONDS', 15)),
      channelCacheTtl:
          Duration(seconds: intEnv('CHANNEL_CACHE_TTL_SECONDS', 15)),
      categoryCacheTtl:
          Duration(seconds: intEnv('CATEGORY_CACHE_TTL_SECONDS', 60)),
    );
  }
}
