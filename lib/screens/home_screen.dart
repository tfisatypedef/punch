import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../design/app_colors.dart';
import '../design/app_dimensions.dart';
import '../design/formatters.dart';
import '../design/widgets/live_card.dart';
import '../design/widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1400 ? 6 : width >= 1000 ? 4 : width >= 600 ? 3 : 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.lg, AppSize.lg, AppSize.lg, AppSize.xxl),
      children: [
        const _FeaturedHero(),
        const SizedBox(height: AppSize.xl),
        const SectionHeader(title: 'Top Live Categories', actionLabel: 'View all'),
        const SizedBox(height: AppSize.md),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: MockData.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSize.sm),
            itemBuilder: (_, i) {
              final c = MockData.categories[i];
              return _CategoryChip(name: c.name, color: c.color);
            },
          ),
        ),
        const SizedBox(height: AppSize.xl),
        const SectionHeader(title: 'Recommended for you', actionLabel: 'View all'),
        const SizedBox(height: AppSize.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
              mainAxisSpacing: AppSize.xl,
              crossAxisSpacing: AppSize.xl,
              childAspectRatio: liveCardAspectRatio(columns),
            ),
          itemCount: MockData.streams.length,
          itemBuilder: (_, i) => LiveCard(
            stream: MockData.streams[i],
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _FeaturedHero extends StatelessWidget {
  const _FeaturedHero();

  @override
  Widget build(BuildContext context) {
    final s = MockData.streams.first;
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSize.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            s.accent.withValues(alpha: 0.9),
            s.accent.withValues(alpha: 0.35),
            Neon.surfaceBase,
          ],
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSize.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Neon.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'FEATURED',
                    style: TextStyle(
                      color: Neon.textOnPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: AppSize.md),
                Text(
                  s.streamer,
                  style: const TextStyle(
                    color: Neon.textOnSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSize.xs),
                Text(
                  s.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Neon.textBase, fontSize: 15),
                ),
                const SizedBox(height: AppSize.md),
                Row(
                  children: [
                    const Icon(Icons.visibility, color: Neon.textOnSurface, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      compactNumber(s.viewers),
                      style: const TextStyle(
                        color: Neon.textOnSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSize.lg),
                    FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: Neon.primary,
                        foregroundColor: Neon.textOnPrimary,
                      ),
                      child: const Text('Watch now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String name;
  final Color color;

  const _CategoryChip({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.md, vertical: AppSize.sm),
      decoration: BoxDecoration(
        color: Neon.surfaceHighest,
        borderRadius: BorderRadius.circular(AppSize.pillRadius),
      ),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(
            name,
            style: const TextStyle(color: Neon.textBase, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
