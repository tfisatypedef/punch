import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../design/app_colors.dart';
import '../design/app_dimensions.dart';
import '../design/formatters.dart';
import '../design/widgets/search_and_pill.dart';
import 'browse_screen.dart';
import 'home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Scaffold(
      body: Row(
        children: [
          if (isWide) const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopBar(
                  searchController: _searchController,
                  showNav: isWide,
                  onTab: (i) => setState(() => _index = i),
                  currentTab: _index,
                ),
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    children: const [HomeScreen(), BrowseScreen()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              backgroundColor: Neon.surfaceLowest,
              indicatorColor: Neon.primary.withValues(alpha: 0.2),
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'Browse'),
              ],
            ),
    );
  }
}

class TopBar extends StatelessWidget {
  final TextEditingController searchController;
  final bool showNav;
  final int currentTab;
  final ValueChanged<int> onTab;

  const TopBar({
    super.key,
    required this.searchController,
    required this.showNav,
    required this.onTab,
    required this.currentTab,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSize.navbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSize.lg),
      decoration: const BoxDecoration(
        color: Neon.surfaceLowest,
        border: Border(bottom: BorderSide(color: Neon.outlineDecorative)),
      ),
      child: Row(
        children: [
          const _Logo(),
          const SizedBox(width: AppSize.xl),
          if (showNav) ...[
            _NavLink(label: 'Home', active: currentTab == 0, onTap: () => onTab(0)),
            const SizedBox(width: AppSize.md),
            _NavLink(label: 'Browse', active: currentTab == 1, onTap: () => onTab(1)),
            _NavLink(label: 'Following', active: false, onTap: () {}),
            const SizedBox(width: AppSize.xl),
          ],
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: KickSearchBar(controller: searchController),
            ),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () {},
            child: const Text('Log in'),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLink({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSize.controlRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.md, vertical: AppSize.sm),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Neon.textOnSurface : Neon.neutral400,
            fontSize: 15,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Neon.primary,
            borderRadius: BorderRadius.circular(AppSize.sm),
          ),
          child: const Text(
            'P',
            style: TextStyle(
              color: Neon.textOnPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppSize.sm),
        const Text(
          'PUNCH',
          style: TextStyle(
            color: Neon.textOnSurface,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSize.sidebarWidth,
      color: Neon.surfaceLowest,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSize.lg),
        children: [
          const _SidebarSection(title: 'FOLLOWING'),
          for (final s in MockData.streams.take(6))
            _SidebarChannel(
              name: s.streamer,
              color: s.accent,
              live: true,
            ),
          const SizedBox(height: AppSize.xl),
          const _SidebarSection(title: 'CATEGORIES'),
          for (final c in MockData.categories.take(8))
            _SidebarCategory(name: c.name, color: c.color, viewers: c.viewers),
        ],
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  final String title;

  const _SidebarSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.lg, 0, AppSize.lg, AppSize.sm),
      child: Text(
        title,
        style: const TextStyle(
          color: Neon.neutral500,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SidebarChannel extends StatelessWidget {
  final String name;
  final Color color;
  final bool live;

  const _SidebarChannel({required this.name, required this.color, required this.live});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: const TextStyle(
            color: Neon.textOnPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(
          color: Neon.textBase,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: live
          ? const Icon(Icons.circle, color: Neon.primary, size: 8)
          : const Icon(Icons.circle, color: Neon.neutral700, size: 8),
      onTap: () {},
    );
  }
}

class _SidebarCategory extends StatelessWidget {
  final String name;
  final Color color;
  final int viewers;

  const _SidebarCategory({required this.name, required this.color, required this.viewers});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      title: Text(name, style: const TextStyle(color: Neon.neutral300, fontSize: 14)),
      trailing: Text(
        compactNumber(viewers),
        style: const TextStyle(color: Neon.neutral600, fontSize: 12),
      ),
      onTap: () {},
    );
  }
}
