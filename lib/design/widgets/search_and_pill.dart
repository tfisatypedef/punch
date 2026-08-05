import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_dimensions.dart';

class KickSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const KickSearchBar({super.key, this.controller, this.onChanged, this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: const TextStyle(color: Neon.textBase),
        decoration: const InputDecoration(
          hintText: 'Search channels and categories',
          prefixIcon: Icon(Icons.search, color: Neon.neutral400, size: 22),
          contentPadding: EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const CategoryPill({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSize.md, vertical: AppSize.sm),
        decoration: BoxDecoration(
          color: selected ? color : Neon.surfaceHighest,
          borderRadius: BorderRadius.circular(AppSize.pillRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!selected)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            if (!selected) const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Neon.textOnPrimary : Neon.textBase,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
