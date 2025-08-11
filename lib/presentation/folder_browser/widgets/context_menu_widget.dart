import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ContextMenuWidget extends StatelessWidget {
  final bool isFolder;
  final Map<String, dynamic> item;
  final Function(String) onActionSelected;

  const ContextMenuWidget({
    super.key,
    required this.isFolder,
    required this.item,
    required this.onActionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          _buildHeader(context, colorScheme),
          SizedBox(height: 3.h),
          if (isFolder)
            ..._buildFolderActions(context, colorScheme)
          else
            ..._buildVideoActions(context, colorScheme),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: isFolder ? 'folder' : 'video_library',
            color: colorScheme.onPrimaryContainer,
            size: 6.w,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item["name"] as String,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (!isFolder) ...[
                SizedBox(height: 0.5.h),
                Text(
                  '${item["duration"]} • ${item["size"]}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFolderActions(
      BuildContext context, ColorScheme colorScheme) {
    return [
      _buildActionItem(
        context,
        colorScheme,
        'scan',
        'Escanear nuevos videos',
        'refresh',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'exclude',
        'Excluir de la biblioteca',
        'visibility_off',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'favorite',
        'Agregar a favoritos',
        'favorite_border',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'rename',
        'Renombrar carpeta',
        'edit',
        false,
      ),
      Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
      _buildActionItem(
        context,
        colorScheme,
        'delete',
        'Eliminar carpeta',
        'delete',
        true,
      ),
    ];
  }

  List<Widget> _buildVideoActions(
      BuildContext context, ColorScheme colorScheme) {
    return [
      _buildActionItem(
        context,
        colorScheme,
        'play',
        'Reproducir video',
        'play_circle_outline',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'playlist',
        'Agregar a playlist',
        'playlist_add',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'share',
        'Compartir video',
        'share',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'favorite',
        'Agregar a favoritos',
        'favorite_border',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'details',
        'Información del video',
        'info_outline',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'rename',
        'Renombrar archivo',
        'edit',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'move',
        'Mover archivo',
        'drive_file_move',
        false,
      ),
      Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
      _buildActionItem(
        context,
        colorScheme,
        'hide',
        'Ocultar video',
        'visibility_off',
        false,
      ),
      _buildActionItem(
        context,
        colorScheme,
        'delete',
        'Eliminar archivo',
        'delete',
        true,
      ),
    ];
  }

  Widget _buildActionItem(
    BuildContext context,
    ColorScheme colorScheme,
    String action,
    String title,
    String iconName,
    bool isDestructive,
  ) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        onActionSelected(action);
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: isDestructive
                  ? AppTheme.errorLight
                  : colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: isDestructive
                          ? AppTheme.errorLight
                          : colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              size: 5.w,
            ),
          ],
        ),
      ),
    );
  }
}
