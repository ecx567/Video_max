import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FolderItemWidget extends StatelessWidget {
  final Map<String, dynamic> folder;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Function(Map<String, dynamic>) onVideoTap;

  const FolderItemWidget({
    super.key,
    required this.folder,
    required this.isExpanded,
    required this.onTap,
    required this.onLongPress,
    required this.onVideoTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildFolderHeader(context, colorScheme),
          if (isExpanded) _buildExpandedContent(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildFolderHeader(BuildContext context, ColorScheme colorScheme) {
    final videoCount = (folder["videos"] as List).length;
    final subfolderCount = (folder["subfolders"] as List).length;

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        onLongPress();
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'folder',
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
                    folder["name"] as String,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      if (videoCount > 0) ...[
                        CustomIconWidget(
                          iconName: 'video_library',
                          color: colorScheme.onSurfaceVariant,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          '$videoCount videos',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                      if (videoCount > 0 && subfolderCount > 0) ...[
                        SizedBox(width: 3.w),
                        Text(
                          '•',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                        SizedBox(width: 3.w),
                      ],
                      if (subfolderCount > 0) ...[
                        CustomIconWidget(
                          iconName: 'folder_open',
                          color: colorScheme.onSurfaceVariant,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          '$subfolderCount folders',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: CustomIconWidget(
                iconName: 'expand_more',
                color: colorScheme.onSurfaceVariant,
                size: 6.w,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context, ColorScheme colorScheme) {
    final videos = folder["videos"] as List;
    final subfolders = folder["subfolders"] as List;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        children: [
          if (subfolders.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'folder_open',
                    color: colorScheme.primary,
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Subfolders',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            ...subfolders.map((subfolder) =>
                _buildSubfolderItem(context, subfolder, colorScheme)),
          ],
          if (videos.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'video_library',
                    color: colorScheme.primary,
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Videos',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            ...videos
                .map((video) => _buildVideoItem(context, video, colorScheme)),
          ],
          SizedBox(height: 1.h),
        ],
      ),
    );
  }

  Widget _buildSubfolderItem(BuildContext context,
      Map<String, dynamic> subfolder, ColorScheme colorScheme) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        // Navigate to subfolder
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'folder',
              color: colorScheme.onSurfaceVariant,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                subfolder["name"] as String,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: colorScheme.onSurfaceVariant,
              size: 5.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoItem(BuildContext context, Map<String, dynamic> video,
      ColorScheme colorScheme) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onVideoTap(video);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 16.w,
                height: 9.w,
                color: colorScheme.surfaceContainerHighest,
                child: CustomImageWidget(
                  imageUrl: video["thumbnail"] as String,
                  width: 16.w,
                  height: 9.w,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video["name"] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 0.5.h),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          video["codec"] as String,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        video["duration"] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '•',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        video["size"] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'play_circle_outline',
              color: colorScheme.primary,
              size: 6.w,
            ),
          ],
        ),
      ),
    );
  }
}
