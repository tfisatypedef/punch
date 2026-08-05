import 'package:punch_shared/shared.dart';
import 'package:test/test.dart';

void main() {
  group('StreamDto.fromFeedJson', () {
    test('parses a livestream feed item', () {
      final dto = StreamDto.fromFeedJson({
        'id': '019fd2ca-e888-7275-8541-abad717f352f',
        'title': 'MASSIVE 15 POINT...wait',
        'viewer_count': 3310,
        'thumbnail': {'src': 'https://images.kick.com/thumb.webp'},
        'start_time': '2026-08-05T16:39:01Z',
        'channel': {
          'id': 1772249,
          'slug': 'destiny',
          'profile_pic': 'https://files.kick.com/pic.webp',
          'username': 'Destiny',
        },
        'category': {'id': 343, 'name': 'Factorio', 'slug': 'factorio'},
        'language': 'en',
        'is_mature': false,
      });

      expect(dto.id, '019fd2ca-e888-7275-8541-abad717f352f');
      expect(dto.title, 'MASSIVE 15 POINT...wait');
      expect(dto.viewerCount, 3310);
      expect(dto.thumbnailUrl, 'https://images.kick.com/thumb.webp');
      expect(dto.streamer, 'Destiny');
      expect(dto.streamerSlug, 'destiny');
      expect(dto.streamerAvatarUrl, 'https://files.kick.com/pic.webp');
      expect(dto.category, 'Factorio');
      expect(dto.categorySlug, 'factorio');
      expect(dto.language, 'en');
      expect(dto.isMature, isFalse);
      expect(dto.startTime, DateTime.utc(2026, 8, 5, 16, 39, 1));
    });
  });

  group('StreamDto.fromChannelLivestream', () {
    test('parses the v2 channel livestream object', () {
      final dto = StreamDto.fromChannelLivestream({
        'id': 120795008,
        'session_title': 'MASSIVE 15 POINT...wait',
        'is_live': true,
        'start_time': '2026-08-05 16:39:01',
        'viewer_count': 3310,
        'thumbnail': {'url': 'https://stream.kick.com/thumb0.jpg'},
        'lang_iso': 'en',
        'is_mature': false,
        'categories': [
          {'id': 343, 'name': 'Factorio', 'slug': 'factorio'},
        ],
      }, streamer: 'Destiny', streamerSlug: 'destiny', streamerAvatarUrl: '');

      expect(dto.id, '120795008');
      expect(dto.title, 'MASSIVE 15 POINT...wait');
      expect(dto.viewerCount, 3310);
      expect(dto.category, 'Factorio');
      expect(dto.streamer, 'Destiny');
      expect(dto.startTime, DateTime.utc(2026, 8, 5, 16, 39, 1));
    });

    test('handles a null livestream', () {
      final dto = StreamDto.fromChannelLivestream(null,
          streamer: 'xqc', streamerSlug: 'xqc', streamerAvatarUrl: '');
      expect(dto.id, '');
      expect(dto.streamer, 'xqc');
      expect(dto.viewerCount, 0);
    });
  });

  group('StreamDto json round-trip', () {
    test('toJson then fromJson preserves fields', () {
      final dto = StreamDto.fromFeedJson({
        'id': 'abc',
        'title': 't',
        'viewer_count': 5,
        'thumbnail': {'src': 'u'},
        'channel': {'slug': 's', 'username': 'U', 'profile_pic': 'a'},
        'category': {'name': 'C', 'slug': 'c'},
        'start_time': '2026-08-05T16:39:01Z',
      });
      final copy = StreamDto.fromJson(dto.toJson());
      expect(copy.id, dto.id);
      expect(copy.title, dto.title);
      expect(copy.viewerCount, dto.viewerCount);
      expect(copy.thumbnailUrl, dto.thumbnailUrl);
      expect(copy.streamer, dto.streamer);
      expect(copy.category, dto.category);
      expect(copy.startTime, dto.startTime);
    });
  });

  group('CategoryDto', () {
    test('fromTopJson', () {
      final dto = CategoryDto.fromTopJson({
        'id': 15,
        'name': 'Just Chatting',
        'slug': 'just-chatting',
        'viewers': 209926,
        'banner': {'src': 'https://img/banner.webp'},
      });
      expect(dto.id, 15);
      expect(dto.name, 'Just Chatting');
      expect(dto.viewers, 209926);
      expect(dto.bannerUrl, 'https://img/banner.webp');
    });

    test('fromFlatJson', () {
      final dto = CategoryDto.fromFlatJson({
        'id': 1,
        'name': 'Games',
        'slug': 'games',
        'icon': '🕹️',
      });
      expect(dto.name, 'Games');
      expect(dto.icon, '🕹️');
      expect(dto.viewers, 0);
    });

    test('json round-trip', () {
      final dto = CategoryDto.fromTopJson({
        'id': 15,
        'name': 'Just Chatting',
        'slug': 'just-chatting',
        'viewers': 100,
        'banner': {'src': 'b'},
      });
      expect(CategoryDto.fromJson(dto.toJson()).viewers, 100);
    });
  });

  group('ChannelDto', () {
    test('parses a live channel', () {
      final dto = ChannelDto.fromJson({
        'id': 1772249,
        'slug': 'destiny',
        'is_banned': false,
        'verified': true,
        'followers_count': 1141876,
        'playback_url': 'https://fa7.m3u8?token=x',
        'user': {'id': 1823122, 'username': 'Destiny', 'profile_pic': 'p'},
        'chatroom': {'id': 42},
        'livestream': {
          'id': 120795008,
          'session_title': 'MASSIVE 15 POINT...wait',
          'viewer_count': 3310,
        },
      });

      expect(dto.id, 1772249);
      expect(dto.slug, 'destiny');
      expect(dto.verified, isTrue);
      expect(dto.followersCount, 1141876);
      expect(dto.chatroomId, 42);
      expect(dto.playbackUrl, startsWith('https://fa7.m3u8'));
      expect(dto.isLive, isTrue);
      expect(dto.livestream?.title, 'MASSIVE 15 POINT...wait');
      expect(dto.livestream?.streamer, 'Destiny');
    });

    test('parses an offline channel', () {
      final dto = ChannelDto.fromJson({
        'id': 668,
        'slug': 'xqc',
        'is_banned': false,
        'verified': false,
        'followers_count': 100,
        'playback_url': '',
        'user': {'username': 'xQc'},
        'livestream': null,
      });
      expect(dto.isLive, isFalse);
      expect(dto.livestream, isNull);
    });

    test('treats a livestream marked is_live:false as offline', () {
      final dto = ChannelDto.fromJson({
        'id': 668,
        'slug': 'xqc',
        'is_banned': false,
        'verified': false,
        'followers_count': 100,
        'playback_url': 'https://stale.m3u8?token=old',
        'user': {'username': 'xQc'},
        'livestream': {
          'id': 1,
          'session_title': 'stale',
          'viewer_count': 0,
          'is_live': false,
        },
      });
      expect(dto.isLive, isFalse);
      expect(dto.livestream, isNull);
    });

    test('tolerates string-typed numbers from the v2 API', () {
      final dto = ChannelDto.fromJson({
        'id': '1772249',
        'slug': 'destiny',
        'is_banned': false,
        'verified': false,
        'followers_count': '140581',
        'playback_url': 'u',
        'user': {'username': 'Destiny'},
        'chatroom': {'id': '42'},
        'livestream': null,
      });
      expect(dto.id, 1772249);
      expect(dto.followersCount, 140581);
      expect(dto.chatroomId, 42);
    });

    test('ChannelDto json round-trip', () {
      final dto = ChannelDto.fromJson({
        'id': 1,
        'slug': 's',
        'is_banned': false,
        'verified': false,
        'followers_count': 3,
        'playback_url': 'u',
        'user': {'username': 'U'},
        'chatroom': {'id': 7},
        'livestream': null,
      });
      final copy = ChannelDto.fromJson(dto.toJson());
      expect(copy.slug, 's');
      expect(copy.chatroomId, 7);
      expect(copy.isLive, isFalse);
    });
  });
}
