import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../design/app_colors.dart';
import '../design/app_dimensions.dart';
import '../design/formatters.dart';
import '../design/widgets/live_card.dart';
import '../design/widgets/search_and_pill.dart';
import '../models/kick_models.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  int _tab = 0;
  int _sort = 0;
  int? _selectedCategory;
  List<KickStream> _streams = List.of(MockData.streams);

  static const _tabs = ['Livestreams', 'Categories'];
  static const _sorts = ['Viewers (High to Low)', 'Viewers (Low to High)'];

  void _applyFilter() {
    var list = List.of(MockData.streams);
    if (_selectedCategory != null) {
      list = list
          .where((s) => MockData.categories[_selectedCategory!].name == s.category)
          .toList();
    }
    if (_sort == 0) {
      list.sort((a, b) => b.viewers.compareTo(a.viewers));
    } else {
      list.sort((a, b) => a.viewers.compareTo(b.viewers));
    }
    setState(() => _streams = list);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1400 ? 6 : width >= 1000 ? 4 : width >= 600 ? 3 : 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.lg, AppSize.lg, AppSize.lg, AppSize.xxl),
      children: [
        Text('Browse', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSize.lg),
        SegmentedButton<int>(
          segments: [
            for (var i = 0; i < _tabs.length; i++)
              ButtonSegment(value: i, label: Text(_tabs[i])),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            backgroundColor: Neon.surfaceHighest,
            selectedBackgroundColor: Neon.primary,
            selectedForegroundColor: Neon.textOnPrimary,
            foregroundColor: Neon.textBase,
            side: const BorderSide(color: Neon.outlineDecorative),
          ),
        ),
        if (_tab == 0) ...[
          const SizedBox(height: AppSize.lg),
          Row(
            children: [
              Text('Sort by:', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(width: AppSize.sm),
              DropdownButton<int>(
                value: _sort,
                dropdownColor: Neon.surfaceHighest,
                underline: const SizedBox.shrink(),
                style: const TextStyle(color: Neon.textBase, fontSize: 14),
                items: [
                  for (var i = 0; i < _sorts.length; i++)
                    DropdownMenuItem(value: i, child: Text(_sorts[i])),
                ],
                onChanged: (v) {
                  if (v != null) {
                    _sort = v;
                    _applyFilter();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: AppSize.lg),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: MockData.categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSize.sm),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return _AllPill(
                    selected: _selectedCategory == null,
                    onTap: () {
                      _selectedCategory = null;
                      _applyFilter();
                    },
                  );
                }
                final c = MockData.categories[i - 1];
                return CategoryPill(
                  label: c.name,
                  color: c.color,
                  selected: _selectedCategory == i - 1,
                  onTap: () {
                    _selectedCategory = i - 1;
                    _applyFilter();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSize.lg),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: AppSize.xl,
              crossAxisSpacing: AppSize.xl,
              childAspectRatio: liveCardAspectRatio(columns),
            ),
            itemCount: _streams.length,
            itemBuilder: (_, i) => LiveCard(stream: _streams[i], onTap: () {}),
          ),
        ] else
          _CategoryGrid(selected: _selectedCategory, onSelect: (i) {
            _selectedCategory = i;
            _tab = 0;
            _applyFilter();
          }),
      ],
    );
  }
}

class _AllPill extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _AllPill({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.md, vertical: AppSize.sm),
        decoration: BoxDecoration(
          color: selected ? Neon.primary : Neon.surfaceHighest,
          borderRadius: BorderRadius.circular(AppSize.pillRadius),
        ),
        child: Text(
          'All',
          style: TextStyle(
            color: selected ? Neon.textOnPrimary : Neon.textBase,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final int? selected;
  final ValueChanged<int> onSelect;

  const _CategoryGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1000 ? 4 : width >= 600 ? 3 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: AppSize.lg,
        crossAxisSpacing: AppSize.lg,
        childAspectRatio: 1.6,
      ),
      itemCount: MockData.categories.length,
      itemBuilder: (_, i) {
        final c = MockData.categories[i];
        return GestureDetector(
          onTap: () => onSelect(i),
          child: Container(
            padding: const EdgeInsets.all(AppSize.lg),
            decoration: BoxDecoration(
              color: Neon.surfaceBase,
              borderRadius: BorderRadius.circular(AppSize.cardRadius),
              border: Border.all(
                color: selected == i ? c.color : Neon.outlineDecorative,
                width: selected == i ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(AppSize.sm)),
                  child: const Icon(Icons.videogame_asset, color: Neon.textOnPrimary, size: 20),
                ),
                const SizedBox(height: AppSize.md),
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Neon.textOnSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${compactNumber(c.viewers)} viewers · ${compactNumber(c.streamers)} streams',
                  style: const TextStyle(color: Neon.neutral500, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
