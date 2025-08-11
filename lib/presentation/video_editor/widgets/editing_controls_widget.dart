import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EditingControlsWidget extends StatefulWidget {
  final int selectedTab;
  final Function(int) onTabChanged;
  final double playbackSpeed;
  final Function(double) onSpeedChanged;
  final Map<String, double> colorAdjustments;
  final Function(String, double) onColorAdjustmentChanged;
  final String selectedFilter;
  final Function(String) onFilterChanged;
  final bool mirrorHorizontal;
  final bool mirrorVertical;
  final Function(bool, bool) onMirrorChanged;

  const EditingControlsWidget({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.playbackSpeed,
    required this.onSpeedChanged,
    required this.colorAdjustments,
    required this.onColorAdjustmentChanged,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.mirrorHorizontal,
    required this.mirrorVertical,
    required this.onMirrorChanged,
  });

  @override
  State<EditingControlsWidget> createState() => _EditingControlsWidgetState();
}

class _EditingControlsWidgetState extends State<EditingControlsWidget>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final PageController _pageController = PageController();

  final List<String> _tabs = [
    'Trim',
    'Speed',
    'Filters',
    'Adjust',
    'Transform'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        widget.onTabChanged(_tabController.index);
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildDragHandle(),
          _buildTabBar(),
          Expanded(
            child: _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: EdgeInsets.only(top: 2.h),
      width: 8.w,
      height: 0.5.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
            .withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(0.25.h),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AppTheme.lightTheme.colorScheme.primary,
        indicatorWeight: 3,
        labelColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        labelStyle: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle:
            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: _tabs
            .map((tab) => Tab(
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    child: Text(tab),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildTabContent() {
    return PageView(
      controller: _pageController,
      onPageChanged: (index) {
        _tabController.animateTo(index);
      },
      children: [
        _buildTrimTab(),
        _buildSpeedTab(),
        _buildFiltersTab(),
        _buildAdjustTab(),
        _buildTransformTab(),
      ],
    );
  }

  Widget _buildTrimTab() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Trim Video',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTrimButton('Split', Icons.content_cut, () {
                HapticFeedback.mediumImpact();
                // Split functionality
              }),
              _buildTrimButton('Delete', Icons.delete_outline, () {
                HapticFeedback.mediumImpact();
                // Delete segment functionality
              }),
              _buildTrimButton('Duplicate', Icons.copy, () {
                HapticFeedback.mediumImpact();
                // Duplicate segment functionality
              }),
            ],
          ),
          SizedBox(height: 3.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: Text(
              'Use the timeline above to adjust trim points. Drag the handles to set start and end positions.',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrimButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(2.w),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: icon.codePoint.toString(),
              size: 6.w,
              color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
            ),
            SizedBox(height: 1.h),
            Text(
              label,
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

  Widget _buildSpeedTab() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Playback Speed',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 3.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: Text(
              '${widget.playbackSpeed.toStringAsFixed(2)}x',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Slider(
            value: widget.playbackSpeed,
            min: 0.25,
            max: 3.0,
            divisions: 11,
            onChanged: (value) {
              HapticFeedback.lightImpact();
              widget.onSpeedChanged(value);
            },
            activeColor: AppTheme.lightTheme.colorScheme.primary,
            inactiveColor:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0.25x', style: AppTheme.lightTheme.textTheme.bodySmall),
              Text('3.0x', style: AppTheme.lightTheme.textTheme.bodySmall),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [0.5, 1.0, 1.5, 2.0]
                .map((speed) => _buildSpeedPreset(speed))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedPreset(double speed) {
    final isSelected = (widget.playbackSpeed - speed).abs() < 0.01;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onSpeedChanged(speed);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(1.5.w),
        ),
        child: Text(
          '${speed}x',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: isSelected
                ? Colors.white
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersTab() {
    final filterCategories = {
      'Natural': ['Vivid', 'Beach', 'Honey', 'Island'],
      'Urban': ['Desert', 'Clay', 'Metro', 'Modern', 'West'],
      'Elegant': ['Palm', 'Blush', 'Alpaca', 'Onyx', 'Eiffel', 'Vogue'],
      'Special': ['Reel', 'Bazaar', 'Vista'],
    };

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: ListView.builder(
              itemCount: filterCategories.length,
              itemBuilder: (context, index) {
                final category = filterCategories.keys.elementAt(index);
                final filters = filterCategories[category]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      child: Text(
                        category,
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 12.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        itemBuilder: (context, filterIndex) {
                          final filter = filters[filterIndex];
                          final isSelected = widget.selectedFilter == filter;

                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              widget.onFilterChanged(filter);
                            },
                            child: Container(
                              width: 20.w,
                              margin: EdgeInsets.only(right: 2.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2.w),
                                border: isSelected
                                    ? Border.all(
                                        color: AppTheme
                                            .lightTheme.colorScheme.primary,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppTheme.lightTheme.colorScheme
                                            .surfaceContainerHighest,
                                        borderRadius:
                                            BorderRadius.circular(2.w),
                                      ),
                                      child: Center(
                                        child: CustomIconWidget(
                                          iconName: 'filter_vintage',
                                          size: 6.w,
                                          color: AppTheme.lightTheme.colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    filter,
                                    style: AppTheme
                                        .lightTheme.textTheme.bodySmall
                                        ?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? AppTheme
                                              .lightTheme.colorScheme.primary
                                          : AppTheme.lightTheme.colorScheme
                                              .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 2.h),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustTab() {
    final adjustments = [
      {'name': 'Brightness', 'key': 'brightness', 'icon': 'brightness_6'},
      {'name': 'Contrast', 'key': 'contrast', 'icon': 'contrast'},
      {'name': 'Saturation', 'key': 'saturation', 'icon': 'palette'},
      {'name': 'Warmth', 'key': 'warmth', 'icon': 'wb_sunny'},
      {'name': 'Highlights', 'key': 'highlights', 'icon': 'highlight'},
      {'name': 'Shadows', 'key': 'shadows', 'icon': 'brightness_2'},
    ];

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Color Adjustments',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: ListView.builder(
              itemCount: adjustments.length,
              itemBuilder: (context, index) {
                final adjustment = adjustments[index];
                final key = adjustment['key'] as String;
                final value = widget.colorAdjustments[key] ?? 0.0;

                return Container(
                  margin: EdgeInsets.only(bottom: 3.h),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: adjustment['icon'] as String,
                            size: 5.w,
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              adjustment['name'] as String,
                              style: AppTheme.lightTheme.textTheme.bodyMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            value.toStringAsFixed(1),
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Slider(
                        value: value,
                        min: -100.0,
                        max: 100.0,
                        onChanged: (newValue) {
                          HapticFeedback.lightImpact();
                          widget.onColorAdjustmentChanged(key, newValue);
                        },
                        activeColor: AppTheme.lightTheme.colorScheme.primary,
                        inactiveColor: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.3),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransformTab() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Transform',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTransformButton(
                'Mirror H',
                Icons.flip,
                widget.mirrorHorizontal,
                () {
                  HapticFeedback.mediumImpact();
                  widget.onMirrorChanged(
                      !widget.mirrorHorizontal, widget.mirrorVertical);
                },
              ),
              _buildTransformButton(
                'Mirror V',
                Icons.flip,
                widget.mirrorVertical,
                () {
                  HapticFeedback.mediumImpact();
                  widget.onMirrorChanged(
                      widget.mirrorHorizontal, !widget.mirrorVertical);
                },
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildRotateButton('Rotate Left', Icons.rotate_left, () {
                HapticFeedback.mediumImpact();
                // Rotate left functionality
              }),
              _buildRotateButton('Rotate Right', Icons.rotate_right, () {
                HapticFeedback.mediumImpact();
                // Rotate right functionality
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransformButton(
      String label, IconData icon, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(3.w),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: icon.codePoint.toString(),
              size: 8.w,
              color: isActive
                  ? Colors.white
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 1.h),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isActive
                    ? Colors.white
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRotateButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(3.w),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: icon.codePoint.toString(),
              size: 8.w,
              color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
            ),
            SizedBox(height: 1.h),
            Text(
              label,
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
}
