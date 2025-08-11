import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/subtitle_overlay.dart';
import './widgets/video_controls_overlay.dart';
import './widgets/video_editor_bottom_sheet.dart';
import './widgets/video_gesture_detector.dart';

class VideoPlayer extends StatefulWidget {
  const VideoPlayer({super.key});

  @override
  State<VideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<VideoPlayer>
    with TickerProviderStateMixin {
  // Video playback state
  bool _isPlaying = false;
  bool _isLoading = true;
  bool _isBuffering = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = const Duration(minutes: 5, seconds: 30);
  double _playbackSpeed = 1.0;
  double _volume = 0.7;
  double _brightness = 0.5;

  // UI state
  bool _showControls = true;
  bool _isFullscreen = false;
  Timer? _hideControlsTimer;
  String _aspectRatio = '16:9';

  // Subtitle state
  bool _showSubtitles = true;
  String _currentSubtitle = '';
  TextStyle _subtitleStyle = const TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  Color _subtitleBackgroundColor = Colors.black.withValues(alpha: 0.8);

  // Mock video data
  final Map<String, dynamic> _videoData = {
    "id": 1,
    "title": "Amazing Nature Documentary - Wildlife in 4K",
    "description":
        "Experience the breathtaking beauty of nature with this stunning 4K wildlife documentary featuring exotic animals in their natural habitat.",
    "duration": "05:30",
    "thumbnail":
        "https://images.pexels.com/photos/1054218/pexels-photo-1054218.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    "videoUrl":
        "https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4",
    "resolution": "1920x1080",
    "format": "MP4",
    "codec": "H.264",
    "fileSize": "125.6 MB",
    "uploadDate": "2025-01-10",
    "views": 15420,
    "likes": 892,
    "subtitles": [
      {
        "start": "00:00:05",
        "end": "00:00:08",
        "text": "Welcome to the amazing world of wildlife"
      },
      {
        "start": "00:00:10",
        "end": "00:00:15",
        "text": "Where nature's beauty unfolds before our eyes"
      },
      {
        "start": "00:00:20",
        "end": "00:00:25",
        "text": "Join us on this incredible journey through diverse ecosystems"
      }
    ]
  };

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    _startHideControlsTimer();
    _simulateVideoProgress();
    _simulateSubtitles();
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    super.dispose();
  }

  void _initializePlayer() {
    // Simulate video loading
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isPlaying = true;
        });
      }
    });
  }

  void _simulateVideoProgress() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_isPlaying && !_isBuffering) {
        setState(() {
          _currentPosition = Duration(
            milliseconds:
                (_currentPosition.inMilliseconds + (1000 * _playbackSpeed))
                    .round(),
          );

          if (_currentPosition >= _totalDuration) {
            _currentPosition = _totalDuration;
            _isPlaying = false;
            timer.cancel();
          }
        });
      }
    });
  }

  void _simulateSubtitles() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_showSubtitles) {
        final currentSeconds = _currentPosition.inSeconds;
        String subtitle = '';

        // Simple subtitle simulation
        if (currentSeconds >= 5 && currentSeconds <= 8) {
          subtitle = 'Welcome to the amazing world of wildlife';
        } else if (currentSeconds >= 10 && currentSeconds <= 15) {
          subtitle = 'Where nature\'s beauty unfolds before our eyes';
        } else if (currentSeconds >= 20 && currentSeconds <= 25) {
          subtitle =
              'Join us on this incredible journey through diverse ecosystems';
        }

        if (_currentSubtitle != subtitle) {
          setState(() {
            _currentSubtitle = subtitle;
          });
        }
      }
    });
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _showControlsTemporarily() {
    setState(() {
      _showControls = true;
    });
    _startHideControlsTimer();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _startHideControlsTimer();
    } else {
      _hideControlsTimer?.cancel();
    }

    HapticFeedback.mediumImpact();
  }

  void _seekTo(Duration position) {
    setState(() {
      // Manually clamp the duration between zero and total duration
      if (position < Duration.zero) {
        _currentPosition = Duration.zero;
      } else if (position > _totalDuration) {
        _currentPosition = _totalDuration;
      } else {
        _currentPosition = position;
      }
    });
    HapticFeedback.lightImpact();
  }

  void _changeSpeed(double speed) {
    setState(() {
      _playbackSpeed = speed;
    });
    HapticFeedback.lightImpact();
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }

    HapticFeedback.mediumImpact();
  }

  void _takeScreenshot() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Screenshot saved to gallery'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changeAspectRatio() {
    final ratios = ['16:9', '4:3', '18:9', '19.5:9', '20:9', 'Fill', 'Fit'];
    final currentIndex = ratios.indexOf(_aspectRatio);
    final nextIndex = (currentIndex + 1) % ratios.length;

    setState(() {
      _aspectRatio = ratios[nextIndex];
    });

    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aspect ratio: $_aspectRatio'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openEditor() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VideoEditorBottomSheet(
        videoDuration: _totalDuration,
        currentPosition: _currentPosition,
        onTrimChanged: (start, end) {
          // Handle trim changes
        },
        onSpeedChanged: (speed) {
          _changeSpeed(speed);
        },
        onColorAdjustment: (adjustments) {
          // Handle color adjustments
        },
        onFilterApplied: (filter) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Applied filter: $filter'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        onMirrorHorizontal: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Video mirrored horizontally'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        onMirrorVertical: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Video mirrored vertically'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _handleVerticalDragLeft(double value) {
    setState(() {
      _brightness = value;
    });
  }

  void _handleVerticalDragRight(double value) {
    setState(() {
      _volume = value;
    });
  }

  void _handleHorizontalDrag(double deltaX) {
    final seekAmount = (deltaX / MediaQuery.of(context).size.width) *
        _totalDuration.inMilliseconds;
    final newPosition = Duration(
      milliseconds: (_currentPosition.inMilliseconds + seekAmount).round(),
    );
    _seekTo(newPosition);
  }

  void _handleLongPressStart() {
    setState(() {
      _playbackSpeed = 2.0;
    });
  }

  void _handleLongPressEnd() {
    setState(() {
      _playbackSpeed = 1.0;
    });
  }

  void _handleScaleUpdate(double scale) {
    // Handle pinch-to-zoom
    if (scale > 1.2) {
      _changeAspectRatio();
    }
  }

  void _handleDoubleTapTwoFingers() {
    _changeAspectRatio();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: VideoGestureDetector(
        onSingleTap: _showControlsTemporarily,
        onDoubleTapLeft: () {
          final newPosition = _currentPosition - const Duration(seconds: 10);
          _seekTo(newPosition);
        },
        onDoubleTapRight: () {
          final newPosition = _currentPosition + const Duration(seconds: 10);
          _seekTo(newPosition);
        },
        onVerticalDragLeft: _handleVerticalDragLeft,
        onVerticalDragRight: _handleVerticalDragRight,
        onHorizontalDrag: _handleHorizontalDrag,
        onLongPressStart: _handleLongPressStart,
        onLongPressEnd: _handleLongPressEnd,
        onScaleUpdate: _handleScaleUpdate,
        onDoubleTapTwoFingers: _handleDoubleTapTwoFingers,
        child: Stack(
          children: [
            // Video player area
            Center(
              child: AspectRatio(
                aspectRatio: _getAspectRatio(),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    image: DecorationImage(
                      image: NetworkImage(_videoData['thumbnail']),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: _isLoading
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Loading video...',
                                style: AppTheme.lightTheme.textTheme.bodyLarge
                                    ?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : _isBuffering
                          ? Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                            )
                          : null,
                ),
              ),
            ),

            // Subtitles
            if (_showSubtitles && _currentSubtitle.isNotEmpty)
              SubtitleOverlay(
                currentSubtitle: _currentSubtitle,
                isVisible: true,
                textStyle: _subtitleStyle,
                backgroundColor: _subtitleBackgroundColor,
              ),

            // Controls overlay
            VideoControlsOverlay(
              isVisible: _showControls,
              isPlaying: _isPlaying,
              currentPosition: _currentPosition,
              totalDuration: _totalDuration,
              playbackSpeed: _playbackSpeed,
              onPlayPause: _togglePlayPause,
              onSeek: _seekTo,
              onSpeedChange: _changeSpeed,
              onFullscreen: _toggleFullscreen,
              onEdit: _openEditor,
              onScreenshot: _takeScreenshot,
              onAspectRatio: _changeAspectRatio,
            ),

            // Loading overlay
            if (_isLoading)
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withValues(alpha: 0.8),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 15.w,
                        height: 15.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Initializing VideoMax Pro Player...',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Optimizing for your device',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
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

  double _getAspectRatio() {
    switch (_aspectRatio) {
      case '4:3':
        return 4 / 3;
      case '18:9':
        return 18 / 9;
      case '19.5:9':
        return 19.5 / 9;
      case '20:9':
        return 20 / 9;
      case 'Fill':
        return MediaQuery.of(context).size.aspectRatio;
      case 'Fit':
        return 16 / 9;
      default:
        return 16 / 9;
    }
  }
}