import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PlaylistCardWidget extends StatefulWidget {
  final Map<String, dynamic> playlist;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final bool isSelected;
  final bool isMultiSelectMode;
  final ValueChanged<bool>? onSelectionChanged;

  const PlaylistCardWidget({
    super.key,
    required this.playlist,
    this.onTap,
    this.onEdit,
    this.onShare,
    this.onDelete,
    this.isSelected = false,
    this.isMultiSelectMode = false,
    this.onSelectionChanged,
  });

  @override
  State<PlaylistCardWidget> createState() => _PlaylistCardWidgetState();
}

class _PlaylistCardWidgetState extends State<PlaylistCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  bool _isSwipeRevealed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.3, 0),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleSwipe(DragEndDetails details) {
    if (details.primaryVelocity! > 0) {
      // Swipe right - show edit/share actions
      if (!_isSwipeRevealed) {
        _animationController.forward();
        setState(() => _isSwipeRevealed = true);
      }
    } else if (details.primaryVelocity! < 0) {
      // Swipe left - show delete action
      _showDeleteConfirmation();
    }
  }

  void _resetSwipe() {
    if (_isSwipeRevealed) {
      _animationController.reverse();
      setState(() => _isSwipeRevealed = false);
    }
  }

  void _showDeleteConfirmation() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Eliminar Lista de Reproducción',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${widget.playlist["name"]}"? Esta acción no se puede deshacer.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
              foregroundColor: AppTheme.lightTheme.colorScheme.onError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isMultiSelectMode
          ? () => widget.onSelectionChanged?.call(!widget.isSelected)
          : () {
              _resetSwipe();
              widget.onTap?.call();
            },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        if (!widget.isMultiSelectMode) {
          widget.onSelectionChanged?.call(true);
        }
      },
      onHorizontalDragEnd: widget.isMultiSelectMode ? null : _handleSwipe,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        child: Stack(
          children: [
            // Background actions
            if (_isSwipeRevealed) _buildSwipeActions(),

            // Main card
            SlideTransition(
              position: _slideAnimation,
              child: _buildMainCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeActions() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              onPressed: () {
                _resetSwipe();
                widget.onEdit?.call();
              },
              icon: CustomIconWidget(
                iconName: 'edit',
                color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            SizedBox(width: 2.w),
            IconButton(
              onPressed: () {
                _resetSwipe();
                widget.onShare?.call();
              },
              icon: CustomIconWidget(
                iconName: 'share',
                color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            SizedBox(width: 4.w),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    final thumbnails = (widget.playlist["thumbnails"] as List).cast<String>().take(4).toList();
    final videoCount = widget.playlist["videoCount"] as int;
    final duration = widget.playlist["totalDuration"] as String;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Row(
          children: [
            // Checkbox for multi-select mode
            if (widget.isMultiSelectMode) ...[
              Checkbox(
                value: widget.isSelected,
                onChanged: (value) =>
                    widget.onSelectionChanged?.call(value ?? false),
                activeColor: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(width: 2.w),
            ],

            // Thumbnail grid (2x2)
            _buildThumbnailGrid(thumbnails),

            SizedBox(width: 4.w),

            // Playlist info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.playlist["name"] as String,
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'play_circle_outline',
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 16,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '$videoCount videos',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'access_time',
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 16,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        duration,
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // More options button
            if (!widget.isMultiSelectMode)
              IconButton(
                onPressed: () => _showOptionsMenu(),
                icon: CustomIconWidget(
                  iconName: 'more_vert',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailGrid(List<String> thumbnails) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: thumbnails.isEmpty
            ? Center(
                child: CustomIconWidget(
                  iconName: 'video_library',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 32,
                ),
              )
            : GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 1,
                  crossAxisSpacing: 1,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  if (index < thumbnails.length) {
                    return CustomImageWidget(
                      imageUrl: thumbnails[index],
                      width: 10.w,
                      height: 10.w,
                      fit: BoxFit.cover,
                    );
                  } else {
                    return Container(
                      color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                    );
                  }
                },
              ),
      ),
    );
  }

  void _showOptionsMenu() {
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
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'play_arrow',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text('Reproducir'),
              onTap: () {
                Navigator.pop(context);
                widget.onTap?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'edit',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text('Editar'),
              onTap: () {
                Navigator.pop(context);
                widget.onEdit?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text('Compartir'),
              onTap: () {
                Navigator.pop(context);
                widget.onShare?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete',
                color: AppTheme.lightTheme.colorScheme.error,
                size: 24,
              ),
              title: Text(
                'Eliminar',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.error,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}