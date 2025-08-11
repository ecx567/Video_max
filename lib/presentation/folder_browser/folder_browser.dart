import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/breadcrumb_widget.dart';
import './widgets/context_menu_widget.dart';
import './widgets/folder_item_widget.dart';
import './widgets/scanning_progress_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/sort_options_widget.dart';

class FolderBrowser extends StatefulWidget {
  const FolderBrowser({super.key});

  @override
  State<FolderBrowser> createState() => _FolderBrowserState();
}

class _FolderBrowserState extends State<FolderBrowser>
    with TickerProviderStateMixin {
  String _searchQuery = '';
  bool _isSearching = false;
  bool _isScanning = false;
  int _scannedFiles = 0;
  int _totalFiles = 0;
  String _currentScanPath = '';

  SortOption _currentSortOption = SortOption.name;
  SortOrder _currentSortOrder = SortOrder.ascending;

  List<String> _pathSegments = ['Almacenamiento interno'];
  Set<String> _expandedFolders = {};

  late AnimationController _scanningController;
  late AnimationController _refreshController;

  // Mock data for folder structure
  final List<Map<String, dynamic>> _mockFolders = [
    {
      "id": "1",
      "name": "DCIM",
      "path": "/storage/emulated/0/DCIM",
      "type": "folder",
      "videos": [
        {
          "id": "v1",
          "name": "VID_20250811_143022.mp4",
          "path": "/storage/emulated/0/DCIM/Camera/VID_20250811_143022.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/3945313/pexels-photo-3945313.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "2:34",
          "size": "45.2 MB",
          "codec": "H.264",
          "resolution": "1920x1080",
          "dateModified": "2025-01-11 14:30:22",
        },
        {
          "id": "v2",
          "name": "VID_20250810_192145.mp4",
          "path": "/storage/emulated/0/DCIM/Camera/VID_20250810_192145.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/2519817/pexels-photo-2519817.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "1:47",
          "size": "32.8 MB",
          "codec": "H.265",
          "resolution": "1920x1080",
          "dateModified": "2025-01-10 19:21:45",
        },
      ],
      "subfolders": [
        {
          "id": "sf1",
          "name": "Camera",
          "path": "/storage/emulated/0/DCIM/Camera",
          "type": "folder",
        },
      ],
    },
    {
      "id": "2",
      "name": "Movies",
      "path": "/storage/emulated/0/Movies",
      "type": "folder",
      "videos": [
        {
          "id": "v3",
          "name": "Aventura_Espacial.mkv",
          "path": "/storage/emulated/0/Movies/Aventura_Espacial.mkv",
          "thumbnail":
              "https://images.pexels.com/photos/586063/pexels-photo-586063.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "1:32:15",
          "size": "2.1 GB",
          "codec": "H.265",
          "resolution": "3840x2160",
          "dateModified": "2025-01-09 16:45:30",
        },
        {
          "id": "v4",
          "name": "Documental_Naturaleza.mp4",
          "path": "/storage/emulated/0/Movies/Documental_Naturaleza.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/1054218/pexels-photo-1054218.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "45:22",
          "size": "890 MB",
          "codec": "H.264",
          "resolution": "1920x1080",
          "dateModified": "2025-01-08 20:12:18",
        },
        {
          "id": "v5",
          "name": "Tutorial_Edicion.avi",
          "path": "/storage/emulated/0/Movies/Tutorial_Edicion.avi",
          "thumbnail":
              "https://images.pexels.com/photos/3945313/pexels-photo-3945313.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "12:08",
          "size": "156 MB",
          "codec": "Xvid",
          "resolution": "1280x720",
          "dateModified": "2025-01-07 11:30:45",
        },
      ],
      "subfolders": [],
    },
    {
      "id": "3",
      "name": "Download",
      "path": "/storage/emulated/0/Download",
      "type": "folder",
      "videos": [
        {
          "id": "v6",
          "name": "Conferencia_Tech_2025.mp4",
          "path": "/storage/emulated/0/Download/Conferencia_Tech_2025.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/1181671/pexels-photo-1181671.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "2:15:30",
          "size": "1.8 GB",
          "codec": "H.264",
          "resolution": "1920x1080",
          "dateModified": "2025-01-06 14:22:10",
        },
      ],
      "subfolders": [],
    },
    {
      "id": "4",
      "name": "WhatsApp",
      "path": "/storage/emulated/0/WhatsApp",
      "type": "folder",
      "videos": [
        {
          "id": "v7",
          "name": "VID-20250805-WA0012.mp4",
          "path":
              "/storage/emulated/0/WhatsApp/Media/WhatsApp Video/VID-20250805-WA0012.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/1181671/pexels-photo-1181671.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "0:15",
          "size": "8.5 MB",
          "codec": "H.264",
          "resolution": "720x1280",
          "dateModified": "2025-01-05 09:15:33",
        },
        {
          "id": "v8",
          "name": "VID-20250804-WA0008.mp4",
          "path":
              "/storage/emulated/0/WhatsApp/Media/WhatsApp Video/VID-20250804-WA0008.mp4",
          "thumbnail":
              "https://images.pexels.com/photos/2519817/pexels-photo-2519817.jpeg?auto=compress&cs=tinysrgb&w=400",
          "duration": "0:23",
          "size": "12.3 MB",
          "codec": "H.264",
          "resolution": "720x1280",
          "dateModified": "2025-01-04 16:42:18",
        },
      ],
      "subfolders": [
        {
          "id": "sf2",
          "name": "Media",
          "path": "/storage/emulated/0/WhatsApp/Media",
          "type": "folder",
        },
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _scanningController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _startInitialScan();
  }

  @override
  void dispose() {
    _scanningController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _startInitialScan() async {
    setState(() {
      _isScanning = true;
      _scannedFiles = 0;
      _totalFiles = 100;
      _currentScanPath = '/storage/emulated/0';
    });

    _scanningController.repeat();

    // Simulate scanning process
    for (int i = 0; i <= 100; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (!_isScanning) break;

      setState(() {
        _scannedFiles = i;
        _currentScanPath = '/storage/emulated/0/${_getRandomPath(i)}';
      });
    }

    _scanningController.stop();
    setState(() {
      _isScanning = false;
    });
  }

  String _getRandomPath(int index) {
    final paths = [
      'DCIM',
      'Movies',
      'Download',
      'WhatsApp',
      'Pictures',
      'Music'
    ];
    return paths[index % paths.length];
  }

  List<Map<String, dynamic>> _getFilteredFolders() {
    List<Map<String, dynamic>> filtered = List.from(_mockFolders);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((folder) {
        final folderName = (folder["name"] as String).toLowerCase();
        final videos = folder["videos"] as List;
        final hasMatchingVideo = videos.any((video) => (video["name"] as String)
            .toLowerCase()
            .contains(_searchQuery.toLowerCase()));

        return folderName.contains(_searchQuery.toLowerCase()) ||
            hasMatchingVideo;
      }).toList();
    }

    // Sort folders
    filtered.sort((a, b) {
      switch (_currentSortOption) {
        case SortOption.name:
          final comparison =
              (a["name"] as String).compareTo(b["name"] as String);
          return _currentSortOrder == SortOrder.ascending
              ? comparison
              : -comparison;
        case SortOption.dateModified:
          // For folders, use the most recent video's date
          final aDate = _getMostRecentVideoDate(a);
          final bDate = _getMostRecentVideoDate(b);
          final comparison = aDate.compareTo(bDate);
          return _currentSortOrder == SortOrder.ascending
              ? comparison
              : -comparison;
        case SortOption.fileSize:
          final aSize = _getTotalFolderSize(a);
          final bSize = _getTotalFolderSize(b);
          final comparison = aSize.compareTo(bSize);
          return _currentSortOrder == SortOrder.ascending
              ? comparison
              : -comparison;
        case SortOption.duration:
          final aDuration = _getTotalFolderDuration(a);
          final bDuration = _getTotalFolderDuration(b);
          final comparison = aDuration.compareTo(bDuration);
          return _currentSortOrder == SortOrder.ascending
              ? comparison
              : -comparison;
      }
    });

    return filtered;
  }

  DateTime _getMostRecentVideoDate(Map<String, dynamic> folder) {
    final videos = folder["videos"] as List;
    if (videos.isEmpty) return DateTime(2020);

    DateTime mostRecent = DateTime(2020);
    for (final video in videos) {
      final dateStr = video["dateModified"] as String;
      final date = DateTime.parse(dateStr.replaceAll(' ', 'T'));
      if (date.isAfter(mostRecent)) {
        mostRecent = date;
      }
    }
    return mostRecent;
  }

  double _getTotalFolderSize(Map<String, dynamic> folder) {
    final videos = folder["videos"] as List;
    double totalSize = 0;

    for (final video in videos) {
      final sizeStr = video["size"] as String;
      final sizeValue = double.tryParse(sizeStr.split(' ')[0]) ?? 0;
      final unit = sizeStr.split(' ')[1];

      switch (unit) {
        case 'GB':
          totalSize += sizeValue * 1024;
          break;
        case 'MB':
          totalSize += sizeValue;
          break;
        case 'KB':
          totalSize += sizeValue / 1024;
          break;
      }
    }

    return totalSize;
  }

  double _getTotalFolderDuration(Map<String, dynamic> folder) {
    final videos = folder["videos"] as List;
    double totalDuration = 0;

    for (final video in videos) {
      final durationStr = video["duration"] as String;
      final parts = durationStr.split(':');

      if (parts.length == 2) {
        totalDuration += int.parse(parts[0]) * 60 + int.parse(parts[1]);
      } else if (parts.length == 3) {
        totalDuration += int.parse(parts[0]) * 3600 +
            int.parse(parts[1]) * 60 +
            int.parse(parts[2]);
      }
    }

    return totalDuration;
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
    });
  }

  void _onClearSearch() {
    setState(() {
      _searchQuery = '';
      _isSearching = false;
    });
  }

  void _onSortChanged(SortOption option, SortOrder order) {
    setState(() {
      _currentSortOption = option;
      _currentSortOrder = order;
    });
    Navigator.pop(context);
  }

  void _onFolderTap(String folderId) {
    setState(() {
      if (_expandedFolders.contains(folderId)) {
        _expandedFolders.remove(folderId);
      } else {
        _expandedFolders.add(folderId);
      }
    });
  }

  void _onFolderLongPress(Map<String, dynamic> folder) {
    _showContextMenu(folder, true);
  }

  void _onVideoTap(Map<String, dynamic> video) {
    HapticFeedback.mediumImpact();
    Navigator.pushNamed(context, '/video-player', arguments: video);
  }

  void _showContextMenu(Map<String, dynamic> item, bool isFolder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ContextMenuWidget(
        isFolder: isFolder,
        item: item,
        onActionSelected: (action) =>
            _handleContextAction(action, item, isFolder),
      ),
    );
  }

  void _handleContextAction(
      String action, Map<String, dynamic> item, bool isFolder) {
    switch (action) {
      case 'play':
        Navigator.pushNamed(context, '/video-player', arguments: item);
        break;
      case 'playlist':
        Navigator.pushNamed(context, '/playlist-management',
            arguments: {'video': item});
        break;
      case 'share':
        _shareVideo(item);
        break;
      case 'scan':
        _startFolderScan(item);
        break;
      case 'favorite':
        _toggleFavorite(item);
        break;
      case 'rename':
        _showRenameDialog(item);
        break;
      case 'move':
        _showMoveDialog(item);
        break;
      case 'hide':
        _hideItem(item);
        break;
      case 'delete':
        _showDeleteConfirmation(item, isFolder);
        break;
      case 'details':
        _showVideoDetails(item);
        break;
      case 'exclude':
        _excludeFromLibrary(item);
        break;
    }
  }

  void _shareVideo(Map<String, dynamic> video) {
    // Implement video sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Compartiendo ${video["name"]}...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _startFolderScan(Map<String, dynamic> folder) {
    setState(() {
      _isScanning = true;
      _scannedFiles = 0;
      _totalFiles = 50;
      _currentScanPath = folder["path"] as String;
    });

    _scanningController.repeat();

    // Simulate folder scanning
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _scanningController.stop();
        setState(() {
          _isScanning = false;
        });
      }
    });
  }

  void _toggleFavorite(Map<String, dynamic> item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item["name"]} agregado a favoritos'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRenameDialog(Map<String, dynamic> item) {
    final controller = TextEditingController(text: item["name"] as String);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renombrar'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nuevo nombre',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Archivo renombrado exitosamente'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Renombrar'),
          ),
        ],
      ),
    );
  }

  void _showMoveDialog(Map<String, dynamic> item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Moviendo ${item["name"]}...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _hideItem(Map<String, dynamic> item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item["name"]} ocultado'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {},
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> item, bool isFolder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar ${isFolder ? "carpeta" : "archivo"}'),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${item["name"]}"?\n\n'
          '${isFolder ? "Esta acción eliminará toda la carpeta y su contenido." : "Esta acción no se puede deshacer."}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${item["name"]} eliminado'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showVideoDetails(Map<String, dynamic> video) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
              margin: EdgeInsets.only(left: 42.w, bottom: 2.h),
            ),
            Text(
              'Información del video',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageWidget(
                imageUrl: video["thumbnail"] as String,
                width: double.infinity,
                height: 25.h,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 3.h),
            _buildDetailRow('Nombre', video["name"] as String),
            _buildDetailRow('Duración', video["duration"] as String),
            _buildDetailRow('Tamaño', video["size"] as String),
            _buildDetailRow('Códec', video["codec"] as String),
            _buildDetailRow('Resolución', video["resolution"] as String),
            _buildDetailRow(
                'Fecha modificada', video["dateModified"] as String),
            _buildDetailRow('Ruta', video["path"] as String),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _excludeFromLibrary(Map<String, dynamic> folder) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${folder["name"]} excluido de la biblioteca'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {},
        ),
      ),
    );
  }

  void _onBreadcrumbTap(int index) {
    setState(() {
      _pathSegments = _pathSegments.sublist(0, index + 1);
    });
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SortOptionsWidget(
        currentSortOption: _currentSortOption,
        currentSortOrder: _currentSortOrder,
        onSortChanged: _onSortChanged,
      ),
    );
  }

  void _refreshFolders() async {
    _refreshController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    _refreshController.reset();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Carpetas actualizadas'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredFolders = _getFilteredFolders();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Explorador de carpetas'),
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        actions: [
          IconButton(
            onPressed: _showSortOptions,
            icon: CustomIconWidget(
              iconName: 'sort',
              color: colorScheme.onSurface,
              size: 6.w,
            ),
            tooltip: 'Opciones de ordenamiento',
          ),
          IconButton(
            onPressed: _refreshFolders,
            icon: RotationTransition(
              turns: _refreshController,
              child: CustomIconWidget(
                iconName: 'refresh',
                color: colorScheme.onSurface,
                size: 6.w,
              ),
            ),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Column(
        children: [
          BreadcrumbWidget(
            pathSegments: _pathSegments,
            onSegmentTap: _onBreadcrumbTap,
          ),
          SearchBarWidget(
            searchQuery: _searchQuery,
            onSearchChanged: _onSearchChanged,
            onClearSearch: _onClearSearch,
            isSearching: _isSearching,
          ),
          if (_isScanning)
            ScanningProgressWidget(
              currentPath: _currentScanPath,
              scannedFiles: _scannedFiles,
              totalFiles: _totalFiles,
              onCancel: () {
                setState(() {
                  _isScanning = false;
                });
                _scanningController.stop();
              },
              isScanning: _isScanning,
            ),
          Expanded(
            child: filteredFolders.isEmpty
                ? _buildEmptyState(colorScheme)
                : ListView.builder(
                    padding: EdgeInsets.only(bottom: 2.h),
                    itemCount: filteredFolders.length,
                    itemBuilder: (context, index) {
                      final folder = filteredFolders[index];
                      final folderId = folder["id"] as String;
                      final isExpanded = _expandedFolders.contains(folderId);

                      return FolderItemWidget(
                        folder: folder,
                        isExpanded: isExpanded,
                        onTap: () => _onFolderTap(folderId),
                        onLongPress: () => _onFolderLongPress(folder),
                        onVideoTap: _onVideoTap,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: _searchQuery.isNotEmpty ? 'search_off' : 'folder_open',
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            size: 20.w,
          ),
          SizedBox(height: 3.h),
          Text(
            _searchQuery.isNotEmpty
                ? 'No se encontraron resultados'
                : 'No hay carpetas disponibles',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            _searchQuery.isNotEmpty
                ? 'Intenta con otros términos de búsqueda'
                : 'Escanea tu dispositivo para encontrar videos',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isEmpty) ...[
            SizedBox(height: 4.h),
            ElevatedButton.icon(
              onPressed: _startInitialScan,
              icon: CustomIconWidget(
                iconName: 'refresh',
                color: colorScheme.onPrimary,
                size: 5.w,
              ),
              label: const Text('Escanear dispositivo'),
            ),
          ],
        ],
      ),
    );
  }
}
