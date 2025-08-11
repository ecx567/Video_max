import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/editing_controls_widget.dart';
import './widgets/timeline_widget.dart';
import './widgets/video_preview_widget.dart';

class VideoEditor extends StatefulWidget {
  const VideoEditor({super.key});

  @override
  State<VideoEditor> createState() => _VideoEditorState();
}

class _VideoEditorState extends State<VideoEditor>
    with TickerProviderStateMixin {
  // Video state
  bool _isPlaying = false;
  double _currentPosition = 0.0;
  double _videoDuration = 180.0; // 3 minutes mock duration
  double _trimStart = 0.0;
  double _trimEnd = 180.0;
  double _playbackSpeed = 1.0;

  // Editing state
  int _selectedTab = 0;
  String _selectedFilter = '';
  bool _mirrorHorizontal = false;
  bool _mirrorVertical = false;

  // Color adjustments
  final Map<String, double> _colorAdjustments = {
    'brightness': 0.0,
    'contrast': 0.0,
    'saturation': 0.0,
    'warmth': 0.0,
    'highlights': 0.0,
    'shadows': 0.0,
  };

  // Mock data
  final String _videoUrl =
      'https://images.pexels.com/photos/3945313/pexels-photo-3945313.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1';

  final List<String> _thumbnails = [
    'https://images.pexels.com/photos/3945313/pexels-photo-3945313.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
    'https://images.pexels.com/photos/4009402/pexels-photo-4009402.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
    'https://images.pexels.com/photos/3586966/pexels-photo-3586966.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
    'https://images.pexels.com/photos/4491461/pexels-photo-4491461.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
    'https://images.pexels.com/photos/3760067/pexels-photo-3760067.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
    'https://images.pexels.com/photos/4491461/pexels-photo-4491461.jpeg?auto=compress&cs=tinysrgb&w=200&h=150&dpr=1',
  ];

  // Undo/Redo stacks
  final List<Map<String, dynamic>> _undoStack = [];
  final List<Map<String, dynamic>> _redoStack = [];

  @override
  void initState() {
    super.initState();
    _saveState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAppBar(),
            Expanded(
              child: Column(
                children: [
                  // Video preview (upper two-thirds)
                  VideoPreviewWidget(
                    videoUrl: _videoUrl,
                    isPlaying: _isPlaying,
                    currentPosition: _currentPosition,
                    videoDuration: _videoDuration,
                    onPlayPause: _togglePlayPause,
                    onSeek: _seekToPosition,
                    colorAdjustments: _colorAdjustments,
                    selectedFilter: _selectedFilter,
                    mirrorHorizontal: _mirrorHorizontal,
                    mirrorVertical: _mirrorVertical,
                  ),
                  // Timeline scrubber
                  TimelineWidget(
                    videoDuration: _videoDuration,
                    currentPosition: _currentPosition,
                    trimStart: _trimStart,
                    trimEnd: _trimEnd,
                    onPositionChanged: _seekToPosition,
                    onTrimChanged: _updateTrimPoints,
                    thumbnails: _thumbnails,
                  ),
                  // Editing controls (bottom panel)
                  EditingControlsWidget(
                    selectedTab: _selectedTab,
                    onTabChanged: _changeTab,
                    playbackSpeed: _playbackSpeed,
                    onSpeedChanged: _changePlaybackSpeed,
                    colorAdjustments: _colorAdjustments,
                    onColorAdjustmentChanged: _updateColorAdjustment,
                    selectedFilter: _selectedFilter,
                    onFilterChanged: _changeFilter,
                    mirrorHorizontal: _mirrorHorizontal,
                    mirrorVertical: _mirrorVertical,
                    onMirrorChanged: _updateMirrorSettings,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      height: 8.h,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _showExitDialog();
            },
            child: Container(
              padding: EdgeInsets.all(2.w),
              child: CustomIconWidget(
                iconName: 'close',
                size: 6.w,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Video Editor',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: _canUndo() ? _undo : null,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  child: CustomIconWidget(
                    iconName: 'undo',
                    size: 6.w,
                    color: _canUndo()
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.3),
                  ),
                ),
              ),
              SizedBox(width: 1.w),
              GestureDetector(
                onTap: _canRedo() ? _redo : null,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  child: CustomIconWidget(
                    iconName: 'redo',
                    size: 6.w,
                    color: _canRedo()
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.3),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showExportOptions();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: Text(
                    'Export',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _togglePlayPause() {
    HapticFeedback.lightImpact();
    setState(() {
      _isPlaying = !_isPlaying;
    });
    _saveState();
  }

  void _seekToPosition(double position) {
    setState(() {
      _currentPosition = position.clamp(0.0, _videoDuration);
    });
  }

  void _updateTrimPoints(double start, double end) {
    setState(() {
      _trimStart = start;
      _trimEnd = end;
    });
    _saveState();
  }

  void _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  void _changePlaybackSpeed(double speed) {
    setState(() {
      _playbackSpeed = speed;
    });
    _saveState();
  }

  void _updateColorAdjustment(String key, double value) {
    setState(() {
      _colorAdjustments[key] = value;
    });
    _saveState();
  }

  void _changeFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _saveState();
  }

  void _updateMirrorSettings(bool horizontal, bool vertical) {
    setState(() {
      _mirrorHorizontal = horizontal;
      _mirrorVertical = vertical;
    });
    _saveState();
  }

  void _saveState() {
    final state = {
      'trimStart': _trimStart,
      'trimEnd': _trimEnd,
      'playbackSpeed': _playbackSpeed,
      'colorAdjustments': Map<String, double>.from(_colorAdjustments),
      'selectedFilter': _selectedFilter,
      'mirrorHorizontal': _mirrorHorizontal,
      'mirrorVertical': _mirrorVertical,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    _undoStack.add(state);
    if (_undoStack.length > 20) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  bool _canUndo() => _undoStack.length > 1;
  bool _canRedo() => _redoStack.isNotEmpty;

  void _undo() {
    if (!_canUndo()) return;

    HapticFeedback.mediumImpact();
    final currentState = _undoStack.removeLast();
    _redoStack.add(currentState);

    final previousState = _undoStack.last;
    _restoreState(previousState);
  }

  void _redo() {
    if (!_canRedo()) return;

    HapticFeedback.mediumImpact();
    final state = _redoStack.removeLast();
    _undoStack.add(state);
    _restoreState(state);
  }

  void _restoreState(Map<String, dynamic> state) {
    setState(() {
      _trimStart = state['trimStart'] ?? 0.0;
      _trimEnd = state['trimEnd'] ?? _videoDuration;
      _playbackSpeed = state['playbackSpeed'] ?? 1.0;
      _colorAdjustments.clear();
      _colorAdjustments
          .addAll(Map<String, double>.from(state['colorAdjustments'] ?? {}));
      _selectedFilter = state['selectedFilter'] ?? '';
      _mirrorHorizontal = state['mirrorHorizontal'] ?? false;
      _mirrorVertical = state['mirrorVertical'] ?? false;
    });
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Discard Changes?',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        content: Text(
          'Your changes will be lost if you exit without exporting.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Discard',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
        ),
        child: Column(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Export Video',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Quality Options',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildExportOption(
                      'HD Quality (720p)',
                      'Recommended for sharing',
                      'hd',
                      () => _startExport('720p')),
                  _buildExportOption(
                      'Full HD (1080p)',
                      'Best quality, larger file',
                      'high_quality',
                      () => _startExport('1080p')),
                  _buildExportOption('Compressed (480p)', 'Smaller file size',
                      'compress', () => _startExport('480p')),
                  SizedBox(height: 3.h),
                  Text(
                    'Platform Optimization',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPlatformButton('TikTok', 'video_library',
                          () => _exportForPlatform('TikTok')),
                      _buildPlatformButton('Instagram', 'photo_camera',
                          () => _exportForPlatform('Instagram')),
                      _buildPlatformButton('YouTube', 'play_circle',
                          () => _exportForPlatform('YouTube')),
                      _buildPlatformButton('Discord', 'chat',
                          () => _exportForPlatform('Discord')),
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

  Widget _buildExportOption(
      String title, String subtitle, String iconName, VoidCallback onTap) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: iconName,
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
        onTap();
      },
    );
  }

  Widget _buildPlatformButton(
      String platform, String iconName, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(2.w),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: iconName,
              size: 6.w,
              color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
            ),
            SizedBox(height: 1.h),
            Text(
              platform,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startExport(String quality) {
    final duration = _trimEnd - _trimStart;
    final estimatedSize = _calculateFileSize(quality, duration);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Exporting video in $quality... Estimated size: ${estimatedSize}MB'),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Progress',
          onPressed: () => _showExportProgress(),
        ),
      ),
    );
  }

  void _exportForPlatform(String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Optimizing video for $platform...'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Share',
          onPressed: () => _shareToApp(platform),
        ),
      ),
    );
  }

  String _calculateFileSize(String quality, double duration) {
    final baseSize = duration / 60; // Base size per minute
    switch (quality) {
      case '1080p':
        return (baseSize * 50).toStringAsFixed(1);
      case '720p':
        return (baseSize * 25).toStringAsFixed(1);
      case '480p':
        return (baseSize * 12).toStringAsFixed(1);
      default:
        return (baseSize * 25).toStringAsFixed(1);
    }
  }

  void _showExportProgress() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Exporting Video',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: 0.65,
              backgroundColor: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              '65% Complete - 2:30 remaining',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Background',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _shareToApp(String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening $platform...'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
