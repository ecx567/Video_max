import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom app bar widget implementing contextual design with flexible space
/// that collapses during video playback while preserving essential navigation.
/// Follows Adaptive Minimalism principles for optimal mobile video experiences.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to display in the app bar
  final String title;

  /// Whether to show the back button
  final bool showBackButton;

  /// Custom leading widget (overrides showBackButton if provided)
  final Widget? leading;

  /// List of action widgets to display
  final List<Widget>? actions;

  /// Whether the app bar should be transparent for video overlay
  final bool isTransparent;

  /// Whether to show elevation shadow
  final bool showElevation;

  /// Custom background color (optional)
  final Color? backgroundColor;

  /// Whether to center the title
  final bool centerTitle;

  /// Custom title widget (overrides title string if provided)
  final Widget? titleWidget;

  const CustomAppBar({
    super.key,
    this.title = '',
    this.showBackButton = true,
    this.leading,
    this.actions,
    this.isTransparent = false,
    this.showElevation = true,
    this.backgroundColor,
    this.centerTitle = true,
    this.titleWidget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      title: titleWidget ?? (title.isNotEmpty ? Text(title) : null),
      centerTitle: centerTitle,
      backgroundColor: isTransparent
          ? Colors.transparent
          : backgroundColor ?? colorScheme.surface,
      foregroundColor: isTransparent ? Colors.white : colorScheme.onSurface,
      elevation: isTransparent || !showElevation ? 0 : null,
      scrolledUnderElevation: isTransparent || !showElevation ? 0 : null,
      systemOverlayStyle: isTransparent
          ? SystemUiOverlayStyle.light
          : theme.brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
      leading: leading ??
          (showBackButton && Navigator.canPop(context)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                )
              : null),
      actions: _buildActions(context),
    );
  }

  /// Builds the action widgets with navigation functionality
  List<Widget>? _buildActions(BuildContext context) {
    if (actions != null) return actions;

    // Default actions based on current route
    final currentRoute = ModalRoute.of(context)?.settings.name;

    switch (currentRoute) {
      case '/video-player':
        return [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showShareBottomSheet(context);
            },
            tooltip: 'Share video',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showVideoOptionsBottomSheet(context);
            },
            tooltip: 'More options',
          ),
        ];

      case '/playlist-management':
        return [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement search functionality
            },
            tooltip: 'Search playlists',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showCreatePlaylistBottomSheet(context);
            },
            tooltip: 'Create playlist',
          ),
        ];

      case '/folder-browser':
        return [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showSortOptionsBottomSheet(context);
            },
            tooltip: 'Sort options',
          ),
          IconButton(
            icon: const Icon(Icons.view_module),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Toggle view mode
            },
            tooltip: 'Change view',
          ),
        ];

      case '/video-editor':
        return [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement undo functionality
            },
            tooltip: 'Undo',
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: () {
              HapticFeedback.lightImpact();
              // TODO: Implement redo functionality
            },
            tooltip: 'Redo',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showExportOptionsBottomSheet(context);
            },
            tooltip: 'Export video',
          ),
        ];

      default:
        return null;
    }
  }

  /// Shows share options bottom sheet for video sharing
  void _showShareBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withAlpha(102),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Share Video',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            // Share options would go here
            const Text('Share options coming soon...'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Shows video options bottom sheet
  void _showVideoOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withAlpha(102),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Video Options',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Video Info'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show video info
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Video'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/video-editor');
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/playlist-management');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Shows create playlist bottom sheet
  void _showCreatePlaylistBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withAlpha(102),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Create Playlist',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Playlist Name',
                  hintText: 'Enter playlist name',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Create playlist
                    },
                    child: const Text('Create'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows sort options bottom sheet
  void _showSortOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withAlpha(102),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sort By',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: const Text('Name'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Sort by name
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Date Modified'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Sort by date
              },
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Size'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Sort by size
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Shows export options bottom sheet for video editor
  void _showExportOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withAlpha(102),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Export Video',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.hd),
              title: const Text('HD Quality (720p)'),
              subtitle: const Text('Recommended for sharing'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Export in HD
              },
            ),
            ListTile(
              leading: const Icon(Icons.high_quality),
              title: const Text('Full HD (1080p)'),
              subtitle: const Text('Best quality, larger file'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Export in Full HD
              },
            ),
            ListTile(
              leading: const Icon(Icons.compress),
              title: const Text('Compressed (480p)'),
              subtitle: const Text('Smaller file size'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Export compressed
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
