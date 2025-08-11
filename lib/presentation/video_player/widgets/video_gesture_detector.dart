import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoGestureDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onSingleTap;
  final VoidCallback onDoubleTapLeft;
  final VoidCallback onDoubleTapRight;
  final Function(double) onVerticalDragLeft;
  final Function(double) onVerticalDragRight;
  final Function(double) onHorizontalDrag;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;
  final Function(double) onScaleUpdate;
  final VoidCallback onDoubleTapTwoFingers;

  const VideoGestureDetector({
    super.key,
    required this.child,
    required this.onSingleTap,
    required this.onDoubleTapLeft,
    required this.onDoubleTapRight,
    required this.onVerticalDragLeft,
    required this.onVerticalDragRight,
    required this.onHorizontalDrag,
    required this.onLongPressStart,
    required this.onLongPressEnd,
    required this.onScaleUpdate,
    required this.onDoubleTapTwoFingers,
  });

  @override
  State<VideoGestureDetector> createState() => _VideoGestureDetectorState();
}

class _VideoGestureDetectorState extends State<VideoGestureDetector>
    with TickerProviderStateMixin {
  late AnimationController _seekAnimationController;
  late AnimationController _brightnessAnimationController;
  late AnimationController _volumeAnimationController;
  late Animation<double> _seekAnimation;
  late Animation<double> _brightnessAnimation;
  late Animation<double> _volumeAnimation;

  bool _isLongPressing = false;
  bool _showSeekIndicator = false;
  bool _showBrightnessIndicator = false;
  bool _showVolumeIndicator = false;
  String _seekDirection = '';
  double _brightnessValue = 0.5;
  double _volumeValue = 0.5;
  int _tapCount = 0;
  Offset? _lastTapPosition;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _seekAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _brightnessAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _volumeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _seekAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _seekAnimationController, curve: Curves.easeOut),
    );
    _brightnessAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _brightnessAnimationController, curve: Curves.easeOut),
    );
    _volumeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _volumeAnimationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _seekAnimationController.dispose();
    _brightnessAnimationController.dispose();
    _volumeAnimationController.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final tapX = details.globalPosition.dx;

    _tapCount++;
    _lastTapPosition = details.globalPosition;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_tapCount == 1) {
        // Single tap
        HapticFeedback.lightImpact();
        widget.onSingleTap();
      } else if (_tapCount == 2) {
        // Double tap
        HapticFeedback.mediumImpact();
        if (tapX < screenWidth * 0.4) {
          // Left side double tap - seek backward
          widget.onDoubleTapLeft();
          _showSeekAnimation('backward');
        } else if (tapX > screenWidth * 0.6) {
          // Right side double tap - seek forward
          widget.onDoubleTapRight();
          _showSeekAnimation('forward');
        } else {
          // Center double tap - play/pause
          widget.onSingleTap();
        }
      }
      _tapCount = 0;
    });
  }

  void _handleVerticalDrag(DragUpdateDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dragX = details.globalPosition.dx;
    final deltaY = details.delta.dy;

    if (dragX < screenWidth * 0.5) {
      // Left side - brightness control
      _brightnessValue = (_brightnessValue - deltaY / 200).clamp(0.0, 1.0);
      widget.onVerticalDragLeft(_brightnessValue);
      _showBrightnessIndicator = true;
      _brightnessAnimationController.forward();

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _brightnessAnimationController.reverse();
          setState(() {
            _showBrightnessIndicator = false;
          });
        }
      });
    } else {
      // Right side - volume control
      _volumeValue = (_volumeValue - deltaY / 200).clamp(0.0, 1.0);
      widget.onVerticalDragRight(_volumeValue);
      _showVolumeIndicator = true;
      _volumeAnimationController.forward();

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _volumeAnimationController.reverse();
          setState(() {
            _showVolumeIndicator = false;
          });
        }
      });
    }

    HapticFeedback.selectionClick();
    setState(() {});
  }

  void _handleHorizontalDrag(DragUpdateDetails details) {
    final deltaX = details.delta.dx;
    widget.onHorizontalDrag(deltaX);
    HapticFeedback.selectionClick();
  }

  void _handleLongPressStart() {
    _isLongPressing = true;
    HapticFeedback.heavyImpact();
    widget.onLongPressStart();
    setState(() {});
  }

  void _handleLongPressEnd() {
    _isLongPressing = false;
    widget.onLongPressEnd();
    setState(() {});
  }

  void _handleScale(ScaleUpdateDetails details) {
    if (details.pointerCount == 2) {
      widget.onScaleUpdate(details.scale);
      HapticFeedback.selectionClick();
    }
  }

  void _handleDoubleTapTwoFingers() {
    HapticFeedback.mediumImpact();
    widget.onDoubleTapTwoFingers();
  }

  void _showSeekAnimation(String direction) {
    setState(() {
      _seekDirection = direction;
      _showSeekIndicator = true;
    });

    _seekAnimationController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _seekAnimationController.reverse();
          setState(() {
            _showSeekIndicator = false;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTapUp: _handleTap,
          onPanUpdate: (details) {
            if ((details.delta.dx.abs() - details.delta.dy.abs()).abs() < 10) {
              // More vertical than horizontal
              _handleVerticalDrag(details);
            } else {
              // More horizontal than vertical
              _handleHorizontalDrag(details);
            }
          },
          onLongPressStart: (_) => _handleLongPressStart(),
          onLongPressEnd: (_) => _handleLongPressEnd(),
          onScaleUpdate: _handleScale,
          child: widget.child,
        ),

        // Seek indicator
        if (_showSeekIndicator)
          AnimatedBuilder(
            animation: _seekAnimation,
            builder: (context, child) {
              return Center(
                child: Opacity(
                  opacity: _seekAnimation.value,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: _seekDirection == 'forward'
                              ? 'fast_forward'
                              : 'fast_rewind',
                          color: Colors.white,
                          size: 8.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '10s',
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

        // Brightness indicator
        if (_showBrightnessIndicator)
          AnimatedBuilder(
            animation: _brightnessAnimation,
            builder: (context, child) {
              return Positioned(
                left: 8.w,
                top: 50.h - 15.h,
                child: Opacity(
                  opacity: _brightnessAnimation.value,
                  child: Container(
                    width: 8.w,
                    height: 30.h,
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        CustomIconWidget(
                          iconName: 'brightness_6',
                          color: Colors.white,
                          size: 5.w,
                        ),
                        SizedBox(height: 2.h),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: LinearProgressIndicator(
                              value: _brightnessValue,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.3),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

        // Volume indicator
        if (_showVolumeIndicator)
          AnimatedBuilder(
            animation: _volumeAnimation,
            builder: (context, child) {
              return Positioned(
                right: 8.w,
                top: 50.h - 15.h,
                child: Opacity(
                  opacity: _volumeAnimation.value,
                  child: Container(
                    width: 8.w,
                    height: 30.h,
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        CustomIconWidget(
                          iconName: _volumeValue > 0.5
                              ? 'volume_up'
                              : _volumeValue > 0
                                  ? 'volume_down'
                                  : 'volume_off',
                          color: Colors.white,
                          size: 5.w,
                        ),
                        SizedBox(height: 2.h),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: LinearProgressIndicator(
                              value: _volumeValue,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.3),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

        // Long press indicator
        if (_isLongPressing)
          Center(
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'fast_forward',
                    color: Colors.white,
                    size: 8.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    '2x Speed',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
