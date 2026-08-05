import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_dimensions.dart';
import 'badges.dart';
import '../../models/kick_models.dart';

class LiveCard extends StatelessWidget {
  final KickStream stream;
  final VoidCallback onTap;

  const LiveCard({super.key, required this.stream, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumbnail(stream: stream),
          const SizedBox(height: AppSize.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(stream: stream),
                const SizedBox(width: AppSize.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stream.streamer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stream.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Neon.neutral400,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final KickStream stream;

  const _Thumbnail({required this.stream});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSize.cardRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              stream.accent.withValues(alpha: 0.85),
              stream.accent.withValues(alpha: 0.35),
              Neon.surfaceHighest,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Center(
              child: Icon(
                Icons.play_circle_outline,
                color: Colors.white.withValues(alpha: 0.55),
                size: 44,
              ),
            ),
            Positioned(
              top: AppSize.xs + 2,
              left: AppSize.xs + 2,
              child: const LiveBadge(),
            ),
            Positioned(
              bottom: AppSize.xs + 2,
              left: AppSize.xs + 2,
              child: ViewerCount(viewers: stream.viewers),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final KickStream stream;

  const _Avatar({required this.stream});

  @override
  Widget build(BuildContext context) {
    final initials = stream.streamer.isNotEmpty
        ? stream.streamer[0].toUpperCase()
        : '?';
    return Container(
      width: AppSize.avatar,
      height: AppSize.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: stream.accent,
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Neon.textOnPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
