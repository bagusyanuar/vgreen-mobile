import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';

/// Navigation item descriptor for [DashboardFloatingNavbar].
class DashboardNavItem {
  const DashboardNavItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Floating rounded bottom navigation dock with 4 equal-width tabs,
/// always-visible bottom labels, and solid primary active tab blocks.
class DashboardFloatingNavbar extends StatelessWidget {
  const DashboardFloatingNavbar({
    required this.currentIndex,
    required this.onTap,
    this.items = defaultItems,
    super.key,
  });

  static const List<DashboardNavItem> defaultItems = [
    DashboardNavItem(label: 'Dashboard', icon: LucideIcons.home),
    DashboardNavItem(label: 'Peta', icon: LucideIcons.mapPin),
    DashboardNavItem(label: 'Survey', icon: LucideIcons.clipboardList),
    DashboardNavItem(label: 'Profile', icon: LucideIcons.user),
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<DashboardNavItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          BentoTokens.screenPadding,
          0,
          BentoTokens.screenPadding,
          12,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? colorScheme.surfaceContainerHigh
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(BentoTokens.cardRadius),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = index == currentIndex;

                return Expanded(
                  child: _FloatingNavTile(
                    item: item,
                    isSelected: isSelected,
                    onTap: () => onTap(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavTile extends StatelessWidget {
  const _FloatingNavTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final DashboardNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const itemRadius = 14.0;

    final foregroundColor = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(itemRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(itemRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(itemRadius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: 20,
                color: foregroundColor,
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
