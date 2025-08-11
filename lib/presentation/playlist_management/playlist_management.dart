import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/create_playlist_bottom_sheet.dart';
import './widgets/empty_playlist_state.dart';
import './widgets/multi_select_toolbar.dart';
import './widgets/playlist_card_widget.dart';
import './widgets/playlist_search_delegate.dart';

class PlaylistManagement extends StatefulWidget {
  const PlaylistManagement({super.key});

  @override
  State<PlaylistManagement> createState() => _PlaylistManagementState();
}

class _PlaylistManagementState extends State<PlaylistManagement>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  List<Map<String, dynamic>> _playlists = [];
  Set<int> _selectedPlaylistIds = {};
  bool _isMultiSelectMode = false;
  bool _isLoading = true;

  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadPlaylists();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 &&
          !_fabAnimationController.isCompleted) {
        _fabAnimationController.forward();
      } else if (_scrollController.offset <= 100 &&
          _fabAnimationController.isCompleted) {
        _fabAnimationController.reverse();
      }
    });
  }

  Future<void> _loadPlaylists() async {
    setState(() => _isLoading = true);

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(milliseconds: 1200));

      // Mock playlist data
      final mockPlaylists = [
        {
          "id": 1,
          "name": "Mis Favoritos",
          "description": "Los videos que más me gustan",
          "videoCount": 24,
          "totalDuration": "2h 45m",
          "isPrivate": false,
          "createdAt": DateTime.now().subtract(const Duration(days: 15)),
          "thumbnails": [
            "https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg?auto=compress&cs=tinysrgb&w=400",
            "https://images.pixabay.com/photo-2016/02/13/13/11/oldtimer-1197800_640.jpg",
            "https://images.unsplash.com/photo-1485846234645-a62644f84728?w=400&auto=format&fit=crop&q=60",
            "https://images.pexels.com/photos/2662116/pexels-photo-2662116.jpeg?auto=compress&cs=tinysrgb&w=400"
          ],
        },
        {
          "id": 2,
          "name": "Música Relajante",
          "description": "Videos musicales para relajarse",
          "videoCount": 18,
          "totalDuration": "1h 32m",
          "isPrivate": true,
          "createdAt": DateTime.now().subtract(const Duration(days: 8)),
          "thumbnails": [
            "https://images.pixabay.com/photo-2015/05/15/14/22/music-768762_640.jpg",
            "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=400&auto=format&fit=crop&q=60",
            "https://images.pexels.com/photos/164938/pexels-photo-164938.jpeg?auto=compress&cs=tinysrgb&w=400"
          ],
        },
        {
          "id": 3,
          "name": "Tutoriales de Cocina",
          "description": "Aprende a cocinar platos deliciosos",
          "videoCount": 12,
          "totalDuration": "3h 18m",
          "isPrivate": false,
          "createdAt": DateTime.now().subtract(const Duration(days: 3)),
          "thumbnails": [
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=400",
            "https://images.pixabay.com/photo-2017/05/11/19/44/fresh-fruits-2305192_640.jpg",
            "https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400&auto=format&fit=crop&q=60",
            "https://images.pexels.com/photos/1099680/pexels-photo-1099680.jpeg?auto=compress&cs=tinysrgb&w=400"
          ],
        },
        {
          "id": 4,
          "name": "Documentales Naturaleza",
          "description": "Explora la belleza del mundo natural",
          "videoCount": 8,
          "totalDuration": "4h 22m",
          "isPrivate": false,
          "createdAt": DateTime.now().subtract(const Duration(days: 1)),
          "thumbnails": [
            "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&auto=format&fit=crop&q=60",
            "https://images.pexels.com/photos/147411/italy-mountains-dawn-daybreak-147411.jpeg?auto=compress&cs=tinysrgb&w=400",
            "https://images.pixabay.com/photo-2016/11/29/05/45/astronomy-1867616_640.jpg"
          ],
        },
        {
          "id": 5,
          "name": "Entrenamientos en Casa",
          "description": "Rutinas de ejercicio para hacer en casa",
          "videoCount": 15,
          "totalDuration": "2h 8m",
          "isPrivate": true,
          "createdAt": DateTime.now().subtract(const Duration(hours: 12)),
          "thumbnails": [
            "https://images.pexels.com/photos/863988/pexels-photo-863988.jpeg?auto=compress&cs=tinysrgb&w=400",
            "https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&auto=format&fit=crop&q=60",
            "https://images.pixabay.com/photo-2017/08/07/14/02/man-2604149_640.jpg",
            "https://images.pexels.com/photos/416778/pexels-photo-416778.jpeg?auto=compress&cs=tinysrgb&w=400"
          ],
        },
      ];

      setState(() {
        _playlists = mockPlaylists;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Error al cargar las listas de reproducción');
    }
  }

  Future<void> _refreshPlaylists() async {
    HapticFeedback.lightImpact();
    await _loadPlaylists();
  }

  void _showCreatePlaylistBottomSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CreatePlaylistBottomSheet(
        onCreatePlaylist: _createPlaylist,
      ),
    );
  }

  void _createPlaylist(String name, String description, bool isPrivate) {
    final newPlaylist = {
      "id": _playlists.length + 1,
      "name": name,
      "description": description,
      "videoCount": 0,
      "totalDuration": "0m",
      "isPrivate": isPrivate,
      "createdAt": DateTime.now(),
      "thumbnails": <String>[],
    };

    setState(() {
      _playlists.insert(0, newPlaylist);
    });
  }

  void _showSearchDelegate() {
    HapticFeedback.lightImpact();
    showSearch(
      context: context,
      delegate: PlaylistSearchDelegate(
        playlists: _playlists,
        onPlaylistSelected: _navigateToPlaylistDetail,
      ),
    );
  }

  void _navigateToPlaylistDetail(Map<String, dynamic> playlist) {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      '/video-player',
      arguments: {'playlist': playlist},
    );
  }

  void _toggleMultiSelectMode() {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      if (!_isMultiSelectMode) {
        _selectedPlaylistIds.clear();
      }
    });
  }

  void _togglePlaylistSelection(int playlistId, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedPlaylistIds.add(playlistId);
        if (!_isMultiSelectMode) {
          _isMultiSelectMode = true;
        }
      } else {
        _selectedPlaylistIds.remove(playlistId);
        if (_selectedPlaylistIds.isEmpty) {
          _isMultiSelectMode = false;
        }
      }
    });
  }

  void _selectAllPlaylists() {
    setState(() {
      _selectedPlaylistIds = _playlists.map((p) => p["id"] as int).toSet();
    });
  }

  void _deselectAllPlaylists() {
    setState(() {
      _selectedPlaylistIds.clear();
      _isMultiSelectMode = false;
    });
  }

  void _deleteSelectedPlaylists() {
    setState(() {
      _playlists.removeWhere(
          (playlist) => _selectedPlaylistIds.contains(playlist["id"]));
      _selectedPlaylistIds.clear();
      _isMultiSelectMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Listas de reproducción eliminadas'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            // TODO: Implement undo functionality
          },
        ),
      ),
    );
  }

  void _shareSelectedPlaylists() {
    final selectedPlaylists = _playlists
        .where((playlist) => _selectedPlaylistIds.contains(playlist["id"]))
        .toList();

    // TODO: Implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Compartiendo ${selectedPlaylists.length} listas de reproducción'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _mergeSelectedPlaylists() {
    // TODO: Implement merge functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Función de combinar listas próximamente'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _editPlaylist(Map<String, dynamic> playlist) {
    // TODO: Implement edit functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Editando "${playlist["name"]}"'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _sharePlaylist(Map<String, dynamic> playlist) {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Compartiendo "${playlist["name"]}"'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _deletePlaylist(Map<String, dynamic> playlist) {
    setState(() {
      _playlists.removeWhere((p) => p["id"] == playlist["id"]);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lista "${playlist["name"]}" eliminada'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            setState(() {
              _playlists.add(playlist);
            });
          },
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: _isMultiSelectMode ? null : _buildAppBar(),
      body: Column(
        children: [
          if (_isMultiSelectMode) _buildMultiSelectToolbar(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton:
          _isMultiSelectMode ? null : _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Listas de Reproducción'),
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      actions: [
        IconButton(
          onPressed: _showSearchDelegate,
          icon: CustomIconWidget(
            iconName: 'search',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          tooltip: 'Buscar listas',
        ),
        IconButton(
          onPressed: _playlists.isNotEmpty ? _toggleMultiSelectMode : null,
          icon: CustomIconWidget(
            iconName: 'checklist',
            color: _playlists.isNotEmpty
                ? AppTheme.lightTheme.colorScheme.onSurface
                : AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.5),
            size: 24,
          ),
          tooltip: 'Selección múltiple',
        ),
      ],
    );
  }

  Widget _buildMultiSelectToolbar() {
    return MultiSelectToolbar(
      selectedCount: _selectedPlaylistIds.length,
      isAllSelected: _selectedPlaylistIds.length == _playlists.length,
      onSelectAll: _selectAllPlaylists,
      onDeselectAll: _deselectAllPlaylists,
      onDelete: _deleteSelectedPlaylists,
      onShare: _shareSelectedPlaylists,
      onMerge: _mergeSelectedPlaylists,
      onCancel: () => setState(() {
        _isMultiSelectMode = false;
        _selectedPlaylistIds.clear();
      }),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_playlists.isEmpty) {
      return EmptyPlaylistState(
        onCreatePlaylist: _showCreatePlaylistBottomSheet,
      );
    }

    return RefreshIndicator(
      key: _refreshIndicatorKey,
      onRefresh: _refreshPlaylists,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: 1.h,
          bottom: 10.h, // Space for FAB
        ),
        itemCount: _playlists.length,
        itemBuilder: (context, index) {
          final playlist = _playlists[index];
          final playlistId = playlist["id"] as int;

          return PlaylistCardWidget(
            playlist: playlist,
            isSelected: _selectedPlaylistIds.contains(playlistId),
            isMultiSelectMode: _isMultiSelectMode,
            onTap: () => _navigateToPlaylistDetail(playlist),
            onEdit: () => _editPlaylist(playlist),
            onShare: () => _sharePlaylist(playlist),
            onDelete: () => _deletePlaylist(playlist),
            onSelectionChanged: (isSelected) =>
                _togglePlaylistSelection(playlistId, isSelected),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(height: 2.h),
          Text(
            'Cargando listas de reproducción...',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return ScaleTransition(
      scale: _fabScaleAnimation,
      child: FloatingActionButton.extended(
        onPressed: _showCreatePlaylistBottomSheet,
        icon: CustomIconWidget(
          iconName: 'add',
          color: AppTheme.lightTheme.colorScheme.onPrimary,
          size: 24,
        ),
        label: const Text('Nueva Lista'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
      ),
    );
  }
}
