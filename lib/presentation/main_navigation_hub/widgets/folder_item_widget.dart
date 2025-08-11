import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FolderItemWidget extends StatelessWidget {
  final Map<String, dynamic> folderData;
  final VoidCallback? onTap;
  final bool isGridView;

  const FolderItemWidget({
    super.key,
    required this.folderData,
    this.onTap,
    this.isGridView = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFolder = (folderData["type"] as String?) == "folder";

    if (isGridView) {
      return _buildGridItem(context, theme, colorScheme, isFolder);
    } else {
      return _buildListItem(context, theme, colorScheme, isFolder);
    }
  }

  Widget _buildGridItem(BuildContext context, ThemeData theme,
      ColorScheme colorScheme, bool isFolder) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.all(1.w),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Icon/Thumbnail section
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isFolder
                      ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: isFolder
                    ? Center(
                        child: CustomIconWidget(
                          iconName: 'folder',
                          color: colorScheme.primary,
                          size: 8.w,
                        ),
                      )
                    : ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: CustomImageWidget(
                          imageUrl: (folderData["thumbnail"] as String?) ?? "",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),

            // Info section
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(2.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      (folderData["name"] as String?) ?? "Sin nombre",
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    // Count/Size info
                    Text(
                      isFolder
                          ? '${(folderData["itemCount"] as int?) ?? 0} elementos'
                          : _formatFileSize((folderData["size"] as int?) ?? 0),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, ThemeData theme,
      ColorScheme colorScheme, bool isFolder) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            // Icon/Thumbnail
            Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                color: isFolder
                    ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isFolder
                  ? Center(
                      child: CustomIconWidget(
                        iconName: 'folder',
                        color: colorScheme.primary,
                        size: 6.w,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomImageWidget(
                        imageUrl: (folderData["thumbnail"] as String?) ?? "",
                        width: 12.w,
                        height: 12.w,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),

            SizedBox(width: 3.w),

            // File/Folder info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    (folderData["name"] as String?) ?? "Sin nombre",
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 0.5.h),

                  // Details row
                  Row(
                    children: [
                      // Type/Count info
                      Text(
                        isFolder
                            ? '${(folderData["itemCount"] as int?) ?? 0} elementos'
                            : _getFileExtension(
                                    (folderData["name"] as String?) ?? "")
                                .toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),

                      if (!isFolder) ...[
                        Text(
                          ' • ',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          _formatFileSize((folderData["size"] as int?) ?? 0),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],

                      const Spacer(),

                      // Modified date
                      Text(
                        _formatDate(
                            (folderData["modifiedDate"] as String?) ?? ""),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: 2.w),

            // More options
            CustomIconWidget(
              iconName: 'more_vert',
              color: colorScheme.onSurfaceVariant,
              size: 4.w,
            ),
          ],
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  String _getFileExtension(String fileName) {
    final lastDot = fileName.lastIndexOf('.');
    return lastDot != -1 ? fileName.substring(lastDot + 1) : '';
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return "";

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays}d';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h';
      } else {
        return '${difference.inMinutes}m';
      }
    } catch (e) {
      return "Reciente";
    }
  }
}
