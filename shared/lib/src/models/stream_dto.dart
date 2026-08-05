import '../json_util.dart';

/// A normalized representation of a live stream / livestream, independent of
/// Kick's API schema. Used by both the Punch server and Flutter app.
class StreamDto {
  final String id;
  final String title;
  final int viewerCount;
  final String thumbnailUrl;
  final String streamer;
  final String streamerSlug;
  final String streamerAvatarUrl;
  final String category;
  final String categorySlug;
  final String language;
  final bool isMature;
  final DateTime? startTime;

  const StreamDto({
    required this.id,
    required this.title,
    required this.viewerCount,
    required this.thumbnailUrl,
    required this.streamer,
    required this.streamerSlug,
    required this.streamerAvatarUrl,
    required this.category,
    required this.categorySlug,
    this.language = 'en',
    this.isMature = false,
    this.startTime,
  });

  /// Parses an item from `web.kick.com/api/v1/livestreams`.
  factory StreamDto.fromFeedJson(Map<String, dynamic> json) {
    final channel = json['channel'] as Map<String, dynamic>? ?? const {};
    final category = json['category'] as Map<String, dynamic>? ?? const {};
    final thumbnail = json['thumbnail'] as Map<String, dynamic>? ?? const {};
    return StreamDto(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      viewerCount: toIntOrNull(json['viewer_count']) ?? 0,
      thumbnailUrl: thumbnail['src'] as String? ?? '',
      streamer: channel['username'] as String? ?? '',
      streamerSlug: channel['slug'] as String? ?? '',
      streamerAvatarUrl: channel['profile_pic'] as String? ?? '',
      category: category['name'] as String? ?? '',
      categorySlug: category['slug'] as String? ?? '',
      language: json['language'] as String? ?? 'en',
      isMature: json['is_mature'] as bool? ?? false,
      startTime: _parseDate(json['start_time']),
    );
  }

  /// Parses the nested `livestream` object from `kick.com/api/v2/channels/:slug`.
  factory StreamDto.fromChannelLivestream(
    Map<String, dynamic>? json, {
    required String streamer,
    required String streamerSlug,
    required String streamerAvatarUrl,
  }) {
    if (json == null) {
      return StreamDto(
        id: '',
        title: '',
        viewerCount: 0,
        thumbnailUrl: '',
        streamer: streamer,
        streamerSlug: streamerSlug,
        streamerAvatarUrl: streamerAvatarUrl,
        category: '',
        categorySlug: '',
      );
    }
    final categories = json['categories'] as List<dynamic>? ?? const [];
    final category = categories.isNotEmpty
        ? categories.first as Map<String, dynamic>
        : const <String, dynamic>{};
    final thumbnail = json['thumbnail'] as Map<String, dynamic>? ?? const {};
    return StreamDto(
      id: '${json['id']}',
      title: json['session_title'] as String? ?? '',
      viewerCount: toIntOrNull(json['viewer_count']) ?? 0,
      thumbnailUrl: thumbnail['url'] as String? ?? '',
      streamer: streamer,
      streamerSlug: streamerSlug,
      streamerAvatarUrl: streamerAvatarUrl,
      category: category['name'] as String? ?? '',
      categorySlug: category['slug'] as String? ?? '',
      language: (json['lang_iso'] as String?) ?? 'en',
      isMature: json['is_mature'] as bool? ?? false,
      startTime: _parseDate(json['start_time']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'viewer_count': viewerCount,
        'thumbnail_url': thumbnailUrl,
        'streamer': streamer,
        'streamer_slug': streamerSlug,
        'streamer_avatar_url': streamerAvatarUrl,
        'category': category,
        'category_slug': categorySlug,
        'language': language,
        'is_mature': isMature,
        'start_time': startTime?.toIso8601String(),
      };

  factory StreamDto.fromJson(Map<String, dynamic> json) {
    return StreamDto(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      viewerCount: toIntOrNull(json['viewer_count']) ?? 0,
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      streamer: json['streamer'] as String? ?? '',
      streamerSlug: json['streamer_slug'] as String? ?? '',
      streamerAvatarUrl: json['streamer_avatar_url'] as String? ?? '',
      category: json['category'] as String? ?? '',
      categorySlug: json['category_slug'] as String? ?? '',
      language: json['language'] as String? ?? 'en',
      isMature: json['is_mature'] as bool? ?? false,
      startTime: json['start_time'] is String
          ? _parseDate(json['start_time'] as String)
          : null,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    var normalized = value;
    if (!normalized.endsWith('Z') &&
        !RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(normalized)) {
      normalized = '${normalized.replaceFirst(' ', 'T')}Z';
    }
    return DateTime.tryParse(normalized)?.toUtc();
  }
}
