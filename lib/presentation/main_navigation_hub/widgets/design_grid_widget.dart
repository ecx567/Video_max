import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DesignGridWidget extends StatelessWidget {
  final List<Map<String, dynamic>> videos;
  final int gridColumns;
  final Function(Map<String, dynamic>)? onVideoTap;

  const DesignGridWidget({
    super.key,
    required this.videos,
    this.gridColumns = 2,
    this.onVideoTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GridView.builder(
      padding: EdgeInsets.all(2.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridColumns,
        crossAxisSpacing: 2.w,
        mainAxisSpacing: 2.w,
        childAspectRatio: _getAspectRatio(),
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return _buildGridItem(context, theme, colorScheme, video);
      },
    );
  }

  double _getAspectRatio() {
    switch (gridColumns) {
      case 2:
        return 0.75; // 4:3 ratio for 2x2 grid
      case 3:
        return 0.8; // Slightly taller for 3x3 grid
      case 4:
        return 0.9; // More square for 4x4 grid
      default:
        return 0.75;
    }
  }

  Widget _buildGridItem(BuildContext context, ThemeData theme,
      ColorScheme colorScheme, Map<String, dynamic> video) {
    return GestureDetector(
      onTap: () => onVideoTap?.call(video),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              // Video thumbnail
              Positioned.fill(
                child: CustomImageWidget(
                  imageUrl: (video["thumbnail"] as String?) ?? "",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.6),
                      ],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                ),
              ),

              // Play button (only show for larger grids)
              if (gridColumns <= 3)
                Center(
                  child: Container(
                    width: gridColumns == 2 ? 10.w : 8.w,
                    height: gridColumns == 2 ? 10.w : 8.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: CustomIconWidget(
                      iconName: 'play_arrow',
                      color: colorScheme.primary,
                      size: gridColumns == 2 ? 5.w : 4.w,
                    ),
                  ),
                ),

              // Duration badge
              Positioned(
                top: 1.w,
                right: 1.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: gridColumns <= 2 ? 1.5.w : 1.w,
                    vertical: gridColumns <= 2 ? 0.5.h : 0.3.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _formatDuration((video["duration"] as int?) ?? 0),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontSize: gridColumns <= 2 ? 10.sp : 8.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              // Title (only for 2x2 grid)
              if (gridColumns == 2)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    child: Text(
                      (video["title"] as String?) ?? "Video sin título",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

              // Quality indicator for HD videos
              if ((video["quality"] as String?)?.contains("HD") == true &&
                  gridColumns <= 3)
                Positioned(
                  top: 1.w,
                  left: 1.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 1.w,
                      vertical: 0.3.h,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      'HD',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimary,
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
