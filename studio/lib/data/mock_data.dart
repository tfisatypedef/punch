import 'package:flutter/material.dart';

import '../design/app_colors.dart';
import '../models/kick_models.dart';

class MockData {
  static const List<KickCategory> categories = [
    KickCategory(id: 'just-chatting', name: 'Just Chatting', viewers: 48213, streamers: 4210, color: Neon.purple500),
    KickCategory(id: 'gta', name: 'Grand Theft Auto V', viewers: 32105, streamers: 1842, color: Neon.pink500),
    KickCategory(id: 'cod', name: 'Call of Duty', viewers: 27849, streamers: 1340, color: Neon.orange500),
    KickCategory(id: 'slots', name: 'Slots & Casino', viewers: 25876, streamers: 521, color: Neon.kickOrange),
    KickCategory(id: 'league', name: 'League of Legends', viewers: 19832, streamers: 1120, color: Neon.cyan500),
    KickCategory(id: 'cs', name: 'Counter-Strike 2', viewers: 17654, streamers: 890, color: Neon.blue500),
    KickCategory(id: 'osrs', name: 'Old School RuneScape', viewers: 12908, streamers: 640, color: Neon.green500),
    KickCategory(id: 'music', name: 'Music', viewers: 10456, streamers: 720, color: Neon.red500),
  ];

  static final List<KickStream> streams = [
    _s('1', 'EN BUSCA DE LA CHAMPIONS LEAGUE', 'Westcol', 'Just Chatting', 49202, Neon.purple500),
    _s('2', 'Day 47 of the island — LIVE', 'xQc', 'Just Chatting', 38411, Neon.blue500),
    _s('3', 'RDR DAY 18 — 18+ livestream', 'AdinRoss', 'Just Chatting', 21908, Neon.pink500),
    _s('4', 'CLIPS + IMPORTANT STREAM', 'pirateswap', 'Grand Theft Auto V', 17883, Neon.orange500),
    _s('5', 'Ranked grind to Radiant', 'TenZ', 'Counter-Strike 2', 15420, Neon.cyan500),
    _s('6', 'Chill beats & vibes till late', 'lofilive', 'Music', 12877, Neon.red500),
    _s('7', 'Ironman progress — 99 all', 'Torvesta', 'Old School RuneScape', 10934, Neon.green500),
    _s('8', 'Clutch or kick — tournament', 'Shroud', 'Valorant', 9861, Neon.mint500),
    _s('9', 'Community night — squad games', 'Ninja', 'Fortnite', 8730, Neon.blue500),
    _s('10', 'Deep sea fishing & relax', 'Sushi', 'Just Chatting', 7214, Neon.pink500),
    _s('11', 'Speedrun attempts — any%', 'summit1g', 'Dark Souls III', 6543, Neon.orange500),
    _s('12', 'NEW MAP FULL WIPE', 'fextralife', 'Rust', 5120, Neon.purple500),
  ];

  static KickStream _s(
    String id,
    String title,
    String streamer,
    String category,
    int viewers,
    Color accent,
  ) {
    return KickStream(
      id: id,
      title: title,
      streamer: streamer,
      category: category,
      viewers: viewers,
      thumbnailUrl: '',
      avatarUrl: '',
      accent: accent,
    );
  }
}
