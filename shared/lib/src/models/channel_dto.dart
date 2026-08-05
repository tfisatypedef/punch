import '../json_util.dart';
import 'stream_dto.dart';

/// A normalized channel with its current livestream and HLS playback URL,
/// from `kick.com/api/v2/channels/:slug`.
class ChannelDto {
  final int id;
  final String slug;
  final bool isBanned;
  final bool verified;
  final String streamer;
  final String streamerAvatarUrl;
  final int followersCount;
  final int chatroomId;
  final String playbackUrl;
  final StreamDto? livestream;

  const ChannelDto({
    required this.id,
    required this.slug,
    required this.isBanned,
    required this.verified,
    required this.streamer,
    required this.streamerAvatarUrl,
    required this.followersCount,
    required this.chatroomId,
    required this.playbackUrl,
    this.livestream,
  });

  bool get isLive => livestream != null;

  factory ChannelDto.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    final chatroom = json['chatroom'] as Map<String, dynamic>? ?? const {};
    final chatroomId =
        toIntOrNull(json['chatroom_id']) ??
        toIntOrNull(chatroom['id']) ??
        0;
    final rawLivestream = json['livestream'];
    final isLive = rawLivestream is Map<String, dynamic> &&
        rawLivestream['is_live'] != false;
    final streamer = user['username'] as String? ?? json['slug'] as String? ?? '';
    final slug = json['slug'] as String? ?? '';
    final avatar = user['profile_pic'] as String? ?? '';
    return ChannelDto(
      id: toIntOrNull(json['id']) ?? 0,
      slug: slug,
      isBanned: json['is_banned'] as bool? ?? false,
      verified: json['verified'] as bool? ?? false,
      streamer: streamer,
      streamerAvatarUrl: avatar,
      followersCount: toIntOrNull(json['followers_count']) ?? 0,
      chatroomId: chatroomId,
      playbackUrl: json['playback_url'] as String? ?? '',
      livestream: isLive
          ? StreamDto.fromChannelLivestream(
              rawLivestream,
              streamer: streamer,
              streamerSlug: slug,
              streamerAvatarUrl: avatar,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'is_banned': isBanned,
        'verified': verified,
        'streamer': streamer,
        'streamer_avatar_url': streamerAvatarUrl,
        'followers_count': followersCount,
        'chatroom_id': chatroomId,
        'playback_url': playbackUrl,
        'is_live': isLive,
        'livestream': livestream?.toJson(),
      };
}
