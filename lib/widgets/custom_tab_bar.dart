import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom tab bar widget with gesture-first navigation and adaptive design.
/// Optimized for video content categorization and filtering.
/// Implements Material Design 3 principles with custom styling.
class CustomTabBar extends StatelessWidget {
  /// List of tab labels
  final List<String> tabs;

  /// Current selected tab index
  final int currentIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTap;

  /// Whether tabs should be scrollable
  final bool isScrollable;

  /// Custom indicator color
  final Color? indicatorColor;

  /// Custom label color for selected tab
  final Color? selectedLabelColor;

  /// Custom label color for unselected tabs
  final Color? unselectedLabelColor;

  /// Custom background color
  final Color? backgroundColor;

  /// Whether to show divider below tabs
  final bool showDivider;

  /// Custom tab controller (optional)
  final TabController? controller;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.currentIndex = 0,
    this.onTap,
    this.isScrollable = false,
    this.indicatorColor,
    this.selectedLabelColor,
    this.unselectedLabelColor,
    this.backgroundColor,
    this.showDivider = true,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surface,
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withAlpha(31),
                  width: 1,
                ),
              )
            : null,
      ),
      child: TabBar(
        controller: controller,
        tabs: tabs.map((tab) => _buildTab(context, tab)).toList(),
        isScrollable: isScrollable,
        onTap: (index) {
          HapticFeedback.lightImpact();
          if (onTap != null) {
            onTap!(index);
          }
        },
        indicatorColor: indicatorColor ?? colorScheme.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: selectedLabelColor ?? colorScheme.primary,
        unselectedLabelColor:
            unselectedLabelColor ?? colorScheme.onSurfaceVariant,
        labelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        dividerColor: Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: isScrollable ? 16 : 0,
        ),
        tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
      ),
    );
  }

  /// Builds individual tab with proper padding and styling
  Widget _buildTab(BuildContext context, String label) {
    return Tab(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Specialized tab bar for video categories with predefined tabs
class CustomVideoTabBar extends StatelessWidget {
  /// Current selected tab index
  final int currentIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTap;

  /// Custom tab controller
  final TabController? controller;

  const CustomVideoTabBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      tabs: const [
        'All Videos',
        'Recent',
        'Favorites',
        'Downloaded',
      ],
      currentIndex: currentIndex,
      onTap: onTap,
      controller: controller,
      isScrollable: false,
    );
  }
}

/// Specialized tab bar for playlist management with contextual tabs
class CustomPlaylistTabBar extends StatelessWidget {
  /// Current selected tab index
  final int currentIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTap;

  /// Custom tab controller
  final TabController? controller;

  const CustomPlaylistTabBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      tabs: const [
        'My Playlists',
        'Shared',
        'Recently Played',
      ],
      currentIndex: currentIndex,
      onTap: onTap,
      controller: controller,
      isScrollable: false,
    );
  }
}

/// Specialized tab bar for video editor with editing context tabs
class CustomEditorTabBar extends StatelessWidget {
  /// Current selected tab index
  final int currentIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTap;

  /// Custom tab controller
  final TabController? controller;

  const CustomEditorTabBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      tabs: const [
        'Trim',
        'Effects',
        'Audio',
        'Text',
        'Export',
      ],
      currentIndex: currentIndex,
      onTap: onTap,
      controller: controller,
      isScrollable: true,
    );
  }
}

/// Specialized tab bar for folder browser with sorting and view options
class CustomFolderTabBar extends StatelessWidget {
  /// Current selected tab index
  final int currentIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTap;

  /// Custom tab controller
  final TabController? controller;

  const CustomFolderTabBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      tabs: const [
        'Folders',
        'Grid View',
        'List View',
      ],
      currentIndex: currentIndex,
      onTap: onTap,
      controller: controller,
      isScrollable: false,
    );
  }
}
