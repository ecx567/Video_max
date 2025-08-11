import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoPreviewWidget extends StatefulWidget {
  final String videoUrl;
  final bool isPlaying;
  final double currentPosition;
  final double videoDuration;
  final Function() onPlayPause;
  final Function(double) onSeek;
  final Map<String, double> colorAdjustments;
  final String selectedFilter;
  final bool mirrorHorizontal;
  final bool mirrorVertical;

  const VideoPreviewWidget({
    super.key,
    required this.videoUrl,
    required this.isPlaying,
    required this.currentPosition,
    required this.videoDuration,
    required this.onPlayPause,
    required this.onSeek,
    required this.colorAdjustments,
    required this.selectedFilter,
    required this.mirrorHorizontal,
    required this.mirrorVertical,
  });

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  bool _showControls = true;
  double _brightness = 0.0;
  double _volume = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(4.w)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(4.w)),
        child: Stack(
          children: [
            _buildVideoPlayer(),
            _buildGestureOverlay(),
            if (_showControls) _buildControlsOverlay(),
            _buildBrightnessIndicator(),
            _buildVolumeIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Positioned.fill(
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scale(
            widget.mirrorHorizontal ? -1.0 : 1.0,
            widget.mirrorVertical ? -1.0 : 1.0,
          ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
          ),
          child: Stack(
            children: [
              // Video placeholder with preview image
              Positioned.fill(
                child: CustomImageWidget(
                  imageUrl: widget.videoUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Color adjustments overlay
              if (_hasColorAdjustments())
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getColorAdjustmentOverlay(),
                    ),
                  ),
                ),
              // Filter overlay
              if (widget.selectedFilter.isNotEmpty)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getFilterOverlay(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGestureOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() {
            _showControls = !_showControls;
          });
        },
        onDoubleTapDown: (details) {
          final screenWidth = MediaQuery.of(context).size.width;
          final tapPosition = details.globalPosition.dx;

          if (tapPosition < screenWidth * 0.4) {
            // Double tap left - seek backward 10s
            HapticFeedback.mediumImpact();
            final newPosition =
                (widget.currentPosition - 10).clamp(0.0, widget.videoDuration);
            widget.onSeek(newPosition);
            _showSeekIndicator(-10);
          } else if (tapPosition > screenWidth * 0.6) {
            // Double tap right - seek forward 10s
            HapticFeedback.mediumImpact();
            final newPosition =
                (widget.currentPosition + 10).clamp(0.0, widget.videoDuration);
            widget.onSeek(newPosition);
            _showSeekIndicator(10);
          } else {
            // Double tap center - play/pause
            HapticFeedback.lightImpact();
            widget.onPlayPause();
          }
        },
        onPanStart: (details) {
          final screenWidth = MediaQuery.of(context).size.width;
          final startPosition = details.globalPosition.dx;

          if (startPosition < screenWidth * 0.3) {
            // Left side - brightness control
            _brightness = widget.colorAdjustments['brightness'] ?? 0.0;
          } else if (startPosition > screenWidth * 0.7) {
            // Right side - volume control
            // Volume control would be implemented here
          }
        },
        onPanUpdate: (details) {
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;
          final startPosition = details.globalPosition.dx;
          final deltaY = details.delta.dy;

          if (startPosition < screenWidth * 0.3) {
            // Brightness adjustment
            setState(() {
              _brightness = (_brightness - (deltaY / screenHeight) * 200)
                  .clamp(-100.0, 100.0);
            });
            // Apply brightness change
            // widget.onColorAdjustmentChanged('brightness', _brightness);
          } else if (startPosition > screenWidth * 0.7) {
            // Volume adjustment
            setState(() {
              _volume = (_volume - (deltaY / screenHeight)).clamp(0.0, 1.0);
            });
          }
        },
        child: Container(
          color: Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return AnimatedOpacity(
      opacity: _showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.7),
              Colors.transparent,
              Colors.black.withValues(alpha: 0.7),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Top controls
            Positioned(
              top: 2.h,
              left: 4.w,
              right: 4.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2.w),
                      ),
                      child: CustomIconWidget(
                        iconName: 'arrow_back',
                        size: 6.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showExportOptions();
                        },
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2.w),
                          ),
                          child: CustomIconWidget(
                            iconName: 'share',
                            size: 6.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _captureScreenshot();
                        },
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2.w),
                          ),
                          child: CustomIconWidget(
                            iconName: 'camera_alt',
                            size: 6.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Center play/pause button
            Center(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onPlayPause();
                },
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: widget.isPlaying ? 'pause' : 'play_arrow',
                    size: 12.w,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Bottom progress bar
            Positioned(
              bottom: 2.h,
              left: 4.w,
              right: 4.w,
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        _formatDuration(widget.currentPosition),
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: widget.currentPosition,
                          min: 0.0,
                          max: widget.videoDuration,
                          onChanged: (value) {
                            HapticFeedback.lightImpact();
                            widget.onSeek(value);
                          },
                          activeColor: AppTheme.lightTheme.colorScheme.primary,
                          inactiveColor: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      Text(
                        _formatDuration(widget.videoDuration),
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrightnessIndicator() {
    return AnimatedOpacity(
      opacity: _brightness != (widget.colorAdjustments['brightness'] ?? 0.0)
          ? 1.0
          : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Positioned(
        left: 4.w,
        top: 50.h,
        child: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2.w),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: 'brightness_6',
                size: 6.w,
                color: Colors.white,
              ),
              SizedBox(height: 1.h),
              Text(
                '${(_brightness + 100).round()}%',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeIndicator() {
    return AnimatedOpacity(
      opacity: 0.0, // Would show when volume is being adjusted
      duration: const Duration(milliseconds: 200),
      child: Positioned(
        right: 4.w,
        top: 50.h,
        child: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2.w),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: 'volume_up',
                size: 6.w,
                color: Colors.white,
              ),
              SizedBox(height: 1.h),
              Text(
                '${(_volume * 100).round()}%',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasColorAdjustments() {
    return widget.colorAdjustments.values.any((value) => value != 0.0);
  }

  Color _getColorAdjustmentOverlay() {
    final brightness = widget.colorAdjustments['brightness'] ?? 0.0;
    final contrast = widget.colorAdjustments['contrast'] ?? 0.0;
    final saturation = widget.colorAdjustments['saturation'] ?? 0.0;

    // Simplified color adjustment overlay
    if (brightness > 0) {
      return Colors.white.withValues(alpha: brightness / 200);
    } else if (brightness < 0) {
      return Colors.black.withValues(alpha: (-brightness) / 200);
    }

    return Colors.transparent;
  }

  Color _getFilterOverlay() {
    // Simplified filter overlay based on selected filter
    switch (widget.selectedFilter.toLowerCase()) {
      case 'vivid':
        return Colors.orange.withValues(alpha: 0.1);
      case 'beach':
        return Colors.cyan.withValues(alpha: 0.1);
      case 'honey':
        return Colors.amber.withValues(alpha: 0.1);
      case 'desert':
        return Colors.brown.withValues(alpha: 0.1);
      case 'metro':
        return Colors.blue.withValues(alpha: 0.1);
      case 'palm':
        return Colors.green.withValues(alpha: 0.1);
      case 'blush':
        return Colors.pink.withValues(alpha: 0.1);
      default:
        return Colors.transparent;
    }
  }

  void _showSeekIndicator(int seconds) {
    // Show seek indicator animation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          seconds > 0 ? '+${seconds}s' : '${seconds}s',
          textAlign: TextAlign.center,
        ),
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.black.withValues(alpha: 0.8),
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 2.h),
              width: 8.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(0.25.h),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Text(
                    'Export Video',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildExportOption(
                      'HD Quality (720p)', 'Recommended for sharing', Icons.hd),
                  _buildExportOption('Full HD (1080p)',
                      'Best quality, larger file', Icons.high_quality),
                  _buildExportOption(
                      'Compressed (480p)', 'Smaller file size', Icons.compress),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportOption(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon.codePoint.toString(),
        size: 6.w,
        color: AppTheme.lightTheme.colorScheme.primary,
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        _startExport(title);
      },
    );
  }

  void _captureScreenshot() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Screenshot captured'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _startExport(String quality) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting video in $quality...'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Progress',
          onPressed: () {
            // Show export progress
          },
        ),
      ),
    );
  }

  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.round());
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
