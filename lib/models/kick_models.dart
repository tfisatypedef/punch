import 'package:flutter/material.dart';

class KickStream {
  final String id;
  final String title;
  final String streamer;
  final String category;
  final int viewers;
  final String thumbnailUrl;
  final String avatarUrl;
  final Color accent;

  const KickStream({
    required this.id,
    required this.title,
    required this.streamer,
    required this.category,
    required this.viewers,
    required this.thumbnailUrl,
    required this.avatarUrl,
    required this.accent,
  });
}

class KickCategory {
  final String id;
  final String name;
  final int viewers;
  final int streamers;
  final Color color;

  const KickCategory({
    required this.id,
    required this.name,
    required this.viewers,
    required this.streamers,
    required this.color,
  });
}
