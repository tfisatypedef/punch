import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../formatters.dart';

class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Neon.surfaceLowest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'LIVE',
        style: TextStyle(
          color: Neon.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class ViewerCount extends StatelessWidget {
  final int viewers;

  const ViewerCount({super.key, required this.viewers});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Neon.surfaceLowest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${compactNumber(viewers)} watching',
        style: const TextStyle(
          color: Neon.textOnSurface,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
