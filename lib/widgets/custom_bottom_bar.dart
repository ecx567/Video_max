import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom bottom navigation bar optimized for one-handed operation
/// with gesture-first navigation and contextual actions.
/// Implements Adaptive Minimalism for mobile video applications.
class CustomBottomBar extends StatelessWidget {
  /// Current selected index
  final int currentIndex;

  /// Callback when navigation item is tapped
  final ValueChanged<int>? onTap;

  /// Whether to show labels on navigation items
  final bool showLabels;

  /// Custom background color
  final Color? backgroundColor;

  /// Whether the bottom bar should be transparent
  final bool isTransparent;

  const CustomBottomBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.showLabels = true,
    this.backgroundColor,
    this.isTransparent = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isTransparent
            ? Colors.transparent
            : backgroundColor ?? colorScheme.surface,
        boxShadow: isTransparent
            ? null
            : [
                BoxShadow(
                  color: colorScheme.shadow.withAlpha(20),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
      ),
      child: SafeArea(
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _buildNavigationItems(context),
          ),
        ),
      ),
    );
  }

  /// Builds navigation items with contextual icons and routes
  List<Widget> _buildNavigationItems(BuildContext context) {
    final items = [
      _NavigationItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Home',
        route: '/main-navigation-hub',
        index: 0,
      ),
      _NavigationItem(
        icon: Icons.video_library_outlined,
        activeIcon: Icons.video_library,
        label: 'Library',
        route: '/folder-browser',
        index: 1,
      ),
      _NavigationItem(
        icon: Icons.playlist_play_outlined,
        activeIcon: Icons.playlist_play,
        label: 'Playlists',
        route: '/playlist-management',
        index: 2,
      ),
      _NavigationItem(
        icon: Icons.edit_outlined,
        activeIcon: Icons.edit,
        label: 'Editor',
        route: '/video-editor',
        index: 3,
      ),
    ];

    return items.map((item) => _buildNavigationButton(context, item)).toList();
  }

  /// Builds individual navigation button with haptic feedback
  Widget _buildNavigationButton(BuildContext context, _NavigationItem item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = currentIndex == item.index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();

          if (onTap != null) {
            onTap!(item.index);
          } else {
            // Default navigation behavior
            final currentRoute = ModalRoute.of(context)?.settings.name;
            if (currentRoute != item.route) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                item.route,
                (route) => false,
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with selection indicator
              Container(
                padding: const EdgeInsets.all(8),
                decoration: isSelected
                    ? BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      )
                    : null,
                child: Icon(
                  isSelected ? item.activeIcon : item.icon,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ),

              // Label with fade animation
              if (showLabels) ...[
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: isSelected
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Internal class to represent navigation items
class _NavigationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  final int index;

  const _NavigationItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
    required this.index,
  });
}
