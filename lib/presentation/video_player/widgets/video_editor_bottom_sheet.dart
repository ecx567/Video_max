import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoEditorBottomSheet extends StatefulWidget {
  final Duration videoDuration;
  final Duration currentPosition;
  final Function(Duration, Duration) onTrimChanged;
  final Function(double) onSpeedChanged;
  final Function(Map<String, double>) onColorAdjustment;
  final Function(String) onFilterApplied;
  final VoidCallback onMirrorHorizontal;
  final VoidCallback onMirrorVertical;

  const VideoEditorBottomSheet({
    super.key,
    required this.videoDuration,
    required this.currentPosition,
    required this.onTrimChanged,
    required this.onSpeedChanged,
    required this.onColorAdjustment,
    required this.onFilterApplied,
    required this.onMirrorHorizontal,
    required this.onMirrorVertical,
  });

  @override
  State<VideoEditorBottomSheet> createState() => _VideoEditorBottomSheetState();
}

class _VideoEditorBottomSheetState extends State<VideoEditorBottomSheet>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // Trim values
  Duration _trimStart = Duration.zero;
  Duration _trimEnd = Duration.zero;

  // Speed value
  double _speed = 1.0;

  // Color adjustment values
  double _brightness = 0.0;
  double _contrast = 0.0;
  double _saturation = 0.0;
  double _warmth = 0.0;
  double _highlights = 0.0;
  double _shadows = 0.0;

  // Filter categories
  final List<Map<String, dynamic>> _filterCategories = [
    {
      'name': 'Natural',
      'filters': ['Vivid', 'Beach', 'Honey', 'Island'],
    },
    {
      'name': 'Urban',
      'filters': ['Desert', 'Clay', 'Metro', 'Modern', 'West'],
    },
    {
      'name': 'Elegant',
      'filters': ['Palm', 'Blush', 'Alpaca', 'Onyx', 'Eiffel', 'Vogue'],
    },
    {
      'name': 'Special',
      'filters': ['Reel', 'Bazaar', 'Vista'],
    },
  ];

  String _selectedFilter = 'None';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _trimEnd = widget.videoDuration;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 8.w,
            height: 1.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Video Editor',
                  style: AppTheme.lightTheme.textTheme.titleLarge,
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                    SizedBox(width: 2.w),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/video-editor');
                      },
                      child: Text('Advanced'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Bar
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Trim'),
              Tab(text: 'Speed'),
              Tab(text: 'Colors'),
              Tab(text: 'Filters'),
              Tab(text: 'Transform'),
            ],
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTrimTab(),
                _buildSpeedTab(),
                _buildColorsTab(),
                _buildFiltersTab(),
                _buildTransformTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrimTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trim Video',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 3.h),

          // Timeline visualization
          Container(
            height: 15.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              children: [
                // Video timeline
                Container(
                  width: double.infinity,
                  height: 8.h,
                  margin: EdgeInsets.symmetric(vertical: 3.5.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),

                // Trim handles
                Positioned(
                  left: (_trimStart.inMilliseconds /
                              widget.videoDuration.inMilliseconds) *
                          100.w -
                      8.w,
                  top: 2.h,
                  child: _buildTrimHandle(true),
                ),
                Positioned(
                  left: (_trimEnd.inMilliseconds /
                              widget.videoDuration.inMilliseconds) *
                          100.w -
                      8.w,
                  top: 2.h,
                  child: _buildTrimHandle(false),
                ),
              ],
            ),
          ),
          SizedBox(height: 3.h),

          // Time displays
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Start Time',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                  Text(
                    _formatDuration(_trimStart),
                    style: AppTheme.lightTheme.textTheme.titleMedium,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'End Time',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                  Text(
                    _formatDuration(_trimEnd),
                    style: AppTheme.lightTheme.textTheme.titleMedium,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 3.h),

          // Duration info
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Duration:',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
                Text(
                  _formatDuration(_trimEnd - _trimStart),
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrimHandle(bool isStart) {
    return GestureDetector(
      onPanUpdate: (details) {
        final totalWidth = MediaQuery.of(context).size.width - 8.w;
        final deltaX = details.delta.dx;
        final deltaTime = Duration(
          milliseconds:
              ((deltaX / totalWidth) * widget.videoDuration.inMilliseconds)
                  .round(),
        );

        setState(() {
          if (isStart) {
            final newStart = _trimStart + deltaTime;
            final maxStart = _trimEnd - const Duration(seconds: 1);
            _trimStart = Duration(
              milliseconds: newStart.inMilliseconds
                  .clamp(Duration.zero.inMilliseconds, maxStart.inMilliseconds),
            );
          } else {
            final newEnd = _trimEnd + deltaTime;
            final minEnd = _trimStart + const Duration(seconds: 1);
            _trimEnd = Duration(
              milliseconds: newEnd.inMilliseconds
                  .clamp(minEnd.inMilliseconds, widget.videoDuration.inMilliseconds),
            );
          }
        });

        widget.onTrimChanged(_trimStart, _trimEnd);
        HapticFeedback.selectionClick();
      },
      child: Container(
        width: 4.w,
        height: 11.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Center(
          child: Container(
            width: 1.w,
            height: 6.h,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Playback Speed',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 3.h),

          // Speed slider
          Slider(
            value: _speed,
            min: 0.25,
            max: 3.0,
            divisions: 11,
            label: '${_speed}x',
            onChanged: (value) {
              setState(() {
                _speed = value;
              });
              widget.onSpeedChanged(value);
              HapticFeedback.selectionClick();
            },
          ),

          // Speed presets
          SizedBox(height: 3.h),
          Text(
            'Quick Presets',
            style: AppTheme.lightTheme.textTheme.bodyLarge,
          ),
          SizedBox(height: 2.h),
          Wrap(
            spacing: 3.w,
            runSpacing: 2.h,
            children: [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0]
                .map((speed) => _buildSpeedPreset(speed))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedPreset(double speed) {
    final isSelected = _speed == speed;
    return GestureDetector(
      onTap: () {
        setState(() {
          _speed = speed;
        });
        widget.onSpeedChanged(speed);
        HapticFeedback.lightImpact();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primaryContainer
              : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  width: 2,
                )
              : null,
        ),
        child: Text(
          '${speed}x',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.onPrimaryContainer
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildColorsTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Adjustments',
              style: AppTheme.lightTheme.textTheme.titleMedium,
            ),
            SizedBox(height: 3.h),
            _buildColorSlider('Brightness', _brightness, (value) {
              setState(() => _brightness = value);
              _updateColorAdjustments();
            }),
            _buildColorSlider('Contrast', _contrast, (value) {
              setState(() => _contrast = value);
              _updateColorAdjustments();
            }),
            _buildColorSlider('Saturation', _saturation, (value) {
              setState(() => _saturation = value);
              _updateColorAdjustments();
            }),
            _buildColorSlider('Warmth', _warmth, (value) {
              setState(() => _warmth = value);
              _updateColorAdjustments();
            }),
            _buildColorSlider('Highlights', _highlights, (value) {
              setState(() => _highlights = value);
              _updateColorAdjustments();
            }),
            _buildColorSlider('Shadows', _shadows, (value) {
              setState(() => _shadows = value);
              _updateColorAdjustments();
            }),
            SizedBox(height: 3.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _brightness = 0.0;
                    _contrast = 0.0;
                    _saturation = 0.0;
                    _warmth = 0.0;
                    _highlights = 0.0;
                    _shadows = 0.0;
                  });
                  _updateColorAdjustments();
                },
                child: Text('Reset All'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSlider(
      String label, double value, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyLarge,
            ),
            Text(
              '${(value * 100).round()}',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: -1.0,
          max: 1.0,
          divisions: 200,
          onChanged: (newValue) {
            onChanged(newValue);
            HapticFeedback.selectionClick();
          },
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  Widget _buildFiltersTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 3.h),
          Expanded(
            child: ListView.builder(
              itemCount: _filterCategories.length,
              itemBuilder: (context, index) {
                final category = _filterCategories[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category['name'],
                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      height: 25.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: (category['filters'] as List).length,
                        itemBuilder: (context, filterIndex) {
                          final filter =
                              (category['filters'] as List)[filterIndex];
                          return _buildFilterOption(filter);
                        },
                      ),
                    ),
                    SizedBox(height: 3.h),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(String filterName) {
    final isSelected = _selectedFilter == filterName;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filterName;
        });
        widget.onFilterApplied(filterName);
        HapticFeedback.lightImpact();
      },
      child: Container(
        width: 20.w,
        margin: EdgeInsets.only(right: 3.w),
        child: Column(
          children: [
            Container(
              width: 20.w,
              height: 15.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        width: 3,
                      )
                    : null,
              ),
              child: Center(
                child: Text(
                  filterName[0],
                  style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              filterName,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransformTab() {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transform',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildTransformButton(
                  'Mirror Horizontal',
                  'flip',
                  widget.onMirrorHorizontal,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildTransformButton(
                  'Mirror Vertical',
                  'flip',
                  widget.onMirrorVertical,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'More transform options available in Advanced Editor',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransformButton(
      String label, String iconName, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
              size: 8.w,
            ),
            SizedBox(height: 1.h),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  void _updateColorAdjustments() {
    widget.onColorAdjustment({
      'brightness': _brightness,
      'contrast': _contrast,
      'saturation': _saturation,
      'warmth': _warmth,
      'highlights': _highlights,
      'shadows': _shadows,
    });
  }
}