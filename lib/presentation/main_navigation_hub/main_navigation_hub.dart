import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/design_grid_widget.dart';
import './widgets/folder_item_widget.dart';
import './widgets/playlist_card_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/video_card_widget.dart';

class MainNavigationHub extends StatefulWidget {
  const MainNavigationHub({super.key});

  @override
  State<MainNavigationHub> createState() => _MainNavigationHubState();
}

class _MainNavigationHubState extends State<MainNavigationHub>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;
  String _searchQuery = "";
  int _designGridColumns = 2;

  // Mock data for different sections
  final List<Map<String, dynamic>> _shortsVideos = [
    {
      "id": 1,
      "title": "Aventura en la Montaña",
      "thumbnail":
          "https://images.pexels.com/photos/1624496/pexels-photo-1624496.jpeg",
      "duration": 324,
      "quality": "HD",
      "isFavorite": false,
    },
    {
      "id": 2,
      "title": "Receta de Paella Valenciana",
      "thumbnail":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg",
      "duration": 287,
      "quality": "4K",
      "isFavorite": true,
    },
    {
      "id": 3,
      "title": "Tutorial de Guitarra",
      "thumbnail":
          "https://images.pexels.com/photos/1407322/pexels-photo-1407322.jpeg",
      "duration": 412,
      "quality": "HD",
      "isFavorite": false,
    },
    {
      "id": 4,
      "title": "Viaje por Barcelona",
      "thumbnail":
          "https://images.pexels.com/photos/1388030/pexels-photo-1388030.jpeg",
      "duration": 356,
      "quality": "HD",
      "isFavorite": true,
    },
  ];

  final List<Map<String, dynamic>> _playlists = [
    {
      "id": 1,
      "name": "Mis Favoritos",
      "description": "Los mejores videos que he guardado",
      "thumbnail":
          "https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg",
      "videoCount": 12,
      "totalDuration": 3600,
      "lastUpdated": "2025-08-10T15:30:00Z",
    },
    {
      "id": 2,
      "name": "Tutoriales",
      "description": "Videos educativos y tutoriales",
      "thumbnail":
          "https://images.pexels.com/photos/159711/books-bookstore-book-reading-159711.jpeg",
      "videoCount": 8,
      "totalDuration": 2400,
      "lastUpdated": "2025-08-09T10:15:00Z",
    },
    {
      "id": 3,
      "name": "Viajes",
      "description": "Aventuras y destinos increíbles",
      "thumbnail":
          "https://images.pexels.com/photos/346885/pexels-photo-346885.jpeg",
      "videoCount": 15,
      "totalDuration": 4800,
      "lastUpdated": "2025-08-11T09:45:00Z",
    },
  ];

  final List<Map<String, dynamic>> _folderItems = [
    {
      "name": "Descargas",
      "type": "folder",
      "itemCount": 24,
      "modifiedDate": "2025-08-11T12:00:00Z",
    },
    {
      "name": "Cámara",
      "type": "folder",
      "itemCount": 156,
      "modifiedDate": "2025-08-11T18:30:00Z",
    },
    {
      "name": "video_001.mp4",
      "type": "file",
      "size": 52428800,
      "thumbnail":
          "https://images.pexels.com/photos/1624496/pexels-photo-1624496.jpeg",
      "modifiedDate": "2025-08-11T14:20:00Z",
    },
    {
      "name": "tutorial_guitarra.mkv",
      "type": "file",
      "size": 104857600,
      "thumbnail":
          "https://images.pexels.com/photos/1407322/pexels-photo-1407322.jpeg",
      "modifiedDate": "2025-08-10T16:45:00Z",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        actions: [
          if (_currentIndex == 0) // Shorts section
            IconButton(
              icon: CustomIconWidget(
                iconName: 'video_call',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
              onPressed: () => _showCreateVideoOptions(context),
            ),
          if (_currentIndex == 1) // Playlists section
            IconButton(
              icon: CustomIconWidget(
                iconName: 'add',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
              onPressed: () => _showCreatePlaylistDialog(context),
            ),
          if (_currentIndex == 2) // Folders section
            IconButton(
              icon: CustomIconWidget(
                iconName: 'sort',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
              onPressed: () => _showSortOptions(context),
            ),
          if (_currentIndex == 3) // Design section
            PopupMenuButton<int>(
              icon: CustomIconWidget(
                iconName: 'grid_view',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
              onSelected: (value) {
                setState(() {
                  _designGridColumns = value;
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 2, child: Text('2x2 Grid')),
                PopupMenuItem(value: 3, child: Text('3x3 Grid')),
                PopupMenuItem(value: 4, child: Text('4x4 Grid')),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar (visible in all sections)
          SearchBarWidget(
            hintText: _getSearchHint(),
            onChanged: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
            onFilterTap: () => _showFilterOptions(context),
          ),

          // Main content
          Expanded(
            child: _buildCurrentSection(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(colorScheme),
      floatingActionButton: _buildFloatingActionButton(colorScheme),
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Shorts';
      case 1:
        return 'Listas de Reproducción';
      case 2:
        return 'Carpetas';
      case 3:
        return 'Diseño';
      default:
        return 'VideoMax Pro';
    }
  }

  String _getSearchHint() {
    switch (_currentIndex) {
      case 0:
        return 'Buscar videos cortos...';
      case 1:
        return 'Buscar listas...';
      case 2:
        return 'Buscar archivos...';
      case 3:
        return 'Buscar en galería...';
      default:
        return 'Buscar...';
    }
  }

  Widget _buildCurrentSection() {
    switch (_currentIndex) {
      case 0:
        return _buildShortsSection();
      case 1:
        return _buildPlaylistsSection();
      case 2:
        return _buildFoldersSection();
      case 3:
        return _buildDesignSection();
      default:
        return _buildShortsSection();
    }
  }

  Widget _buildShortsSection() {
    final filteredVideos = _shortsVideos.where((video) {
      if (_searchQuery.isEmpty) return true;
      return (video["title"] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      itemCount: filteredVideos.length,
      itemBuilder: (context, index) {
        final video = filteredVideos[index];
        return VideoCardWidget(
          videoData: video,
          isVertical: true,
          onTap: () => _navigateToVideoPlayer(video),
          onFavorite: () => _toggleFavorite(video),
        );
      },
    );
  }

  Widget _buildPlaylistsSection() {
    final filteredPlaylists = _playlists.where((playlist) {
      if (_searchQuery.isEmpty) return true;
      return (playlist["name"] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      itemCount: filteredPlaylists.length,
      itemBuilder: (context, index) {
        final playlist = filteredPlaylists[index];
        return PlaylistCardWidget(
          playlistData: playlist,
          onTap: () => _navigateToPlaylistManagement(playlist),
          onMoreOptions: () => _showPlaylistOptions(context, playlist),
        );
      },
    );
  }

  Widget _buildFoldersSection() {
    final filteredItems = _folderItems.where((item) {
      if (_searchQuery.isEmpty) return true;
      return (item["name"] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return FolderItemWidget(
          folderData: item,
          onTap: () => _navigateToFolderBrowser(item),
        );
      },
    );
  }

  Widget _buildDesignSection() {
    final filteredVideos = _shortsVideos.where((video) {
      if (_searchQuery.isEmpty) return true;
      return (video["title"] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return DesignGridWidget(
      videos: filteredVideos,
      gridColumns: _designGridColumns,
      onVideoTap: (video) => _navigateToVideoPlayer(video),
    );
  }

  Widget _buildBottomNavigationBar(ColorScheme colorScheme) {
    return Container(
      height: 10.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, 'video_library', 'Shorts', colorScheme),
            _buildNavItem(1, 'playlist_play', 'Listas', colorScheme),
            _buildNavItem(2, 'folder', 'Carpetas', colorScheme),
            _buildNavItem(3, 'dashboard', 'Diseño', colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
      int index, String iconName, String label, ColorScheme colorScheme) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: isSelected
                  ? BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    )
                  : null,
              child: CustomIconWidget(
                iconName: iconName,
                color: isSelected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
                size: 6.w,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isSelected
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton(ColorScheme colorScheme) {
    if (_currentIndex != 0) return null; // Only show in Shorts section

    return FloatingActionButton(
      onPressed: () => _showCreateVideoOptions(context),
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      child: CustomIconWidget(
        iconName: 'add',
        color: colorScheme.onPrimary,
        size: 6.w,
      ),
    );
  }

  // Navigation methods
  void _navigateToVideoPlayer(Map<String, dynamic> video) {
    Navigator.pushNamed(context, '/video-player', arguments: video);
  }

  void _navigateToPlaylistManagement(Map<String, dynamic> playlist) {
    Navigator.pushNamed(context, '/playlist-management', arguments: playlist);
  }

  void _navigateToFolderBrowser(Map<String, dynamic> item) {
    Navigator.pushNamed(context, '/folder-browser', arguments: item);
  }

  void _navigateToVideoEditor() {
    Navigator.pushNamed(context, '/video-editor');
  }

  // Action methods
  void _toggleFavorite(Map<String, dynamic> video) {
    setState(() {
      video["isFavorite"] = !(video["isFavorite"] as bool);
    });
    HapticFeedback.lightImpact();
  }

  void _showCreateVideoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Crear Contenido',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'videocam',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Grabar Video'),
              onTap: () {
                Navigator.pop(context);
                _navigateToVideoEditor();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'video_library',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Seleccionar de Galería'),
              onTap: () {
                Navigator.pop(context);
                _navigateToVideoEditor();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Lista de Reproducción'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre de la lista',
                hintText: 'Ingresa un nombre',
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Describe tu lista',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                // Add new playlist logic here
                Navigator.pop(context);
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Ordenar Por',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'sort_by_alpha',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Nombre'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'access_time',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Fecha de Modificación'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'storage',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Tamaño'),
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showFilterOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Filtros',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'favorite',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Solo Favoritos'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'hd',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Solo HD'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'schedule',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Recientes'),
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showPlaylistOptions(
      BuildContext context, Map<String, dynamic> playlist) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Opciones de Lista',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'edit',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Editar'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Compartir'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete',
                color: Colors.red,
                size: 6.w,
              ),
              title: const Text('Eliminar'),
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
