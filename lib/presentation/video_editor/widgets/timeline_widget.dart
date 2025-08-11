import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TimelineWidget extends StatefulWidget {
  final double videoDuration;
  final double currentPosition;
  final double trimStart;
  final double trimEnd;
  final Function(double) onPositionChanged;
  final Function(double, double) onTrimChanged;
  final List<String> thumbnails;

  const TimelineWidget({
    super.key,
    required this.videoDuration,
    required this.currentPosition,
    required this.trimStart,
    required this.trimEnd,
    required this.onPositionChanged,
    required this.onTrimChanged,
    required this.thumbnails,
  });

  @override
  State<TimelineWidget> createState() => _TimelineWidgetState();
}

class _TimelineWidgetState extends State<TimelineWidget> {
  double _zoomLevel = 1.0;
  double _scrollOffset = 0.0;
  bool _isDraggingStart = false;
  bool _isDraggingEnd = false;
  bool _isDraggingPosition = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildTimelineHeader(),
          Expanded(
            child: _buildTimelineContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader() {
    return Container(
      height: 4.h,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDuration(widget.currentPosition),
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _zoomLevel = (_zoomLevel * 0.8).clamp(0.5, 3.0);
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(1.w),
                  child: CustomIconWidget(
                    iconName: 'zoom_out',
                    size: 4.w,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _zoomLevel = (_zoomLevel * 1.25).clamp(0.5, 3.0);
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(1.w),
                  child: CustomIconWidget(
                    iconName: 'zoom_in',
                    size: 4.w,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          Text(
            _formatDuration(widget.videoDuration),
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineContent() {
    return GestureDetector(
      onScaleStart: (details) {
        HapticFeedback.lightImpact();
      },
      onScaleUpdate: (details) {
        if (details.pointerCount == 2) {
          setState(() {
            _zoomLevel = (_zoomLevel * details.scale).clamp(0.5, 3.0);
          });
        } else {
          final RenderBox renderBox = context.findRenderObject() as RenderBox;
          final localPosition = renderBox.globalToLocal(details.focalPoint);
          final progress =
              (localPosition.dx / renderBox.size.width).clamp(0.0, 1.0);
          final newPosition = progress * widget.videoDuration;

          if ((newPosition - widget.currentPosition).abs() > 0.1) {
            widget.onPositionChanged(newPosition);
          }
        }
      },
      child: Container(
        width: double.infinity,
        child: Stack(
          children: [
            _buildThumbnailTrack(),
            _buildTrimHandles(),
            _buildPositionIndicator(),
            _buildTimeMarkers(),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailTrack() {
    return Container(
      height: 12.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.w),
        child: Row(
          children: widget.thumbnails
              .map((thumbnail) => Expanded(
                    child: Container(
                      margin: EdgeInsets.all(0.5.w),
                      child: CustomImageWidget(
                        imageUrl: thumbnail,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildTrimHandles() {
    final startPosition = (widget.trimStart / widget.videoDuration) * 92.w;
    final endPosition = (widget.trimEnd / widget.videoDuration) * 92.w;

    return Positioned(
      left: 4.w,
      top: 1.h,
      child: Container(
        width: 92.w,
        height: 12.h,
        child: Stack(
          children: [
            // Start trim handle
            Positioned(
              left: startPosition,
              child: GestureDetector(
                onPanStart: (details) {
                  HapticFeedback.mediumImpact();
                  setState(() {
                    _isDraggingStart = true;
                  });
                },
                onPanUpdate: (details) {
                  final RenderBox renderBox =
                      context.findRenderObject() as RenderBox;
                  final localPosition =
                      renderBox.globalToLocal(details.globalPosition);
                  final progress = (localPosition.dx / 92.w).clamp(0.0, 1.0);
                  final newStart = (progress * widget.videoDuration)
                      .clamp(0.0, widget.trimEnd - 1.0);

                  widget.onTrimChanged(newStart, widget.trimEnd);
                },
                onPanEnd: (details) {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _isDraggingStart = false;
                  });
                },
                child: Container(
                  width: 2.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: _isDraggingStart
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: Center(
                    child: Container(
                      width: 0.5.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(0.25.w),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // End trim handle
            Positioned(
              left: endPosition,
              child: GestureDetector(
                onPanStart: (details) {
                  HapticFeedback.mediumImpact();
                  setState(() {
                    _isDraggingEnd = true;
                  });
                },
                onPanUpdate: (details) {
                  final RenderBox renderBox =
                      context.findRenderObject() as RenderBox;
                  final localPosition =
                      renderBox.globalToLocal(details.globalPosition);
                  final progress = (localPosition.dx / 92.w).clamp(0.0, 1.0);
                  final newEnd = (progress * widget.videoDuration)
                      .clamp(widget.trimStart + 1.0, widget.videoDuration);

                  widget.onTrimChanged(widget.trimStart, newEnd);
                },
                onPanEnd: (details) {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _isDraggingEnd = false;
                  });
                },
                child: Container(
                  width: 2.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: _isDraggingEnd
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: Center(
                    child: Container(
                      width: 0.5.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(0.25.w),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPositionIndicator() {
    final position = (widget.currentPosition / widget.videoDuration) * 92.w;

    return Positioned(
      left: 4.w + position,
      top: 0.5.h,
      child: Container(
        width: 0.5.w,
        height: 13.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.secondary,
          borderRadius: BorderRadius.circular(0.25.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeMarkers() {
    return Positioned(
      left: 4.w,
      bottom: 0,
      child: Container(
        width: 92.w,
        height: 2.h,
        child: CustomPaint(
          painter: TimeMarkerPainter(
            duration: widget.videoDuration,
            zoomLevel: _zoomLevel,
            textStyle: AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontSize: 8.sp,
            ),
          ),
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

class TimeMarkerPainter extends CustomPainter {
  final double duration;
  final double zoomLevel;
  final TextStyle textStyle;

  TimeMarkerPainter({
    required this.duration,
    required this.zoomLevel,
    required this.textStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = textStyle.color!.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    final interval = _calculateInterval();
    final markerCount = (duration / interval).ceil();

    for (int i = 0; i <= markerCount; i++) {
      final time = i * interval;
      if (time > duration) break;

      final x = (time / duration) * size.width;

      // Draw marker line
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height * 0.3),
        paint,
      );

      // Draw time text
      final textSpan = TextSpan(
        text: _formatTime(time),
        style: textStyle,
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      final textX = (x - textPainter.width / 2)
          .clamp(0.0, size.width - textPainter.width);
      textPainter.paint(canvas, Offset(textX, size.height * 0.4));
    }
  }

  double _calculateInterval() {
    if (duration <= 30) return 5;
    if (duration <= 60) return 10;
    if (duration <= 300) return 30;
    return 60;
  }

  String _formatTime(double seconds) {
    final duration = Duration(seconds: seconds.round());
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
