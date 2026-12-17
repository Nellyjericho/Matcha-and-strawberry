import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';

/// Descriptor for a single tab in [PixelBottomNavBar].
class PixelNavItem {
  const PixelNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Cozy Japanese stationery bottom navigation bar with safe-area padding
/// so it stays cleanly above Android's system gesture or button bar.
class PixelBottomNavBar extends StatelessWidget {
  const PixelBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<PixelNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: palette.paperBackground,
        border: Border(
          top: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavTabButton(
                    item: items[i],
                    isSelected: i == currentIndex,
                    palette: palette,
                    textTheme: textTheme,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.item,
    required this.isSelected,
    required this.palette,
    required this.textTheme,
    required this.onTap,
  });

  final PixelNavItem item;
  final bool isSelected;
  final AppPalette palette;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? palette.accentStrawberry : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
          border: Border.all(
            color: isSelected ? palette.ink : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: palette.ink,
                    offset: const Offset(2, 2),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? item.activeIcon : item.icon,
              size: 21,
              color: isSelected ? palette.primaryBerry : palette.ink,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
