import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SubtitleOverlay extends StatefulWidget {
  final String currentSubtitle;
  final bool isVisible;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;

  const SubtitleOverlay({
    super.key,
    required this.currentSubtitle,
    this.isVisible = true,
    this.textStyle,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
  });

  @override
  State<SubtitleOverlay> createState() => _SubtitleOverlayState();
}

class _SubtitleOverlayState extends State<SubtitleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isVisible && widget.currentSubtitle.isNotEmpty) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(SubtitleOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && widget.currentSubtitle.isNotEmpty) {
      if (!_animationController.isCompleted) {
        _animationController.forward();
      }
    } else {
      if (_animationController.isCompleted) {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible || widget.currentSubtitle.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 15.h,
      left: 4.w,
      right: 4.w,
      child: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: Center(
              child: Container(
                padding: widget.padding ??
                    EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                decoration: BoxDecoration(
                  color: widget.backgroundColor ??
                      Colors.black.withValues(alpha: 0.8),
                  borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
                ),
                child: Text(
                  widget.currentSubtitle,
                  style: widget.textStyle ??
                      AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        shadows: [
                          Shadow(
                            offset: const Offset(1, 1),
                            blurRadius: 2,
                            color: Colors.black.withValues(alpha: 0.8),
                          ),
                        ],
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SubtitleSettings extends StatefulWidget {
  final TextStyle currentStyle;
  final Color currentBackgroundColor;
  final Function(TextStyle) onStyleChanged;
  final Function(Color) onBackgroundColorChanged;

  const SubtitleSettings({
    super.key,
    required this.currentStyle,
    required this.currentBackgroundColor,
    required this.onStyleChanged,
    required this.onBackgroundColorChanged,
  });

  @override
  State<SubtitleSettings> createState() => _SubtitleSettingsState();
}

class _SubtitleSettingsState extends State<SubtitleSettings> {
  late double _fontSize;
  late Color _textColor;
  late Color _backgroundColor;
  late FontWeight _fontWeight;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.currentStyle.fontSize ?? 14.sp;
    _textColor = widget.currentStyle.color ?? Colors.white;
    _backgroundColor = widget.currentBackgroundColor;
    _fontWeight = widget.currentStyle.fontWeight ?? FontWeight.w500;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtitle Settings',
                style: AppTheme.lightTheme.textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 6.w,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),

          // Preview
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Sample subtitle text',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: _fontSize,
                    fontWeight: _fontWeight,
                    shadows: [
                      Shadow(
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black.withValues(alpha: 0.8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),

          // Font Size
          Text(
            'Font Size',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 2.h),
          Slider(
            value: _fontSize,
            min: 10.sp,
            max: 24.sp,
            divisions: 14,
            label: '${_fontSize.round()}',
            onChanged: (value) {
              setState(() {
                _fontSize = value;
              });
              _updateStyle();
            },
          ),
          SizedBox(height: 3.h),

          // Font Weight
          Text(
            'Font Weight',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              _buildFontWeightOption('Normal', FontWeight.w400),
              SizedBox(width: 3.w),
              _buildFontWeightOption('Medium', FontWeight.w500),
              SizedBox(width: 3.w),
              _buildFontWeightOption('Bold', FontWeight.w700),
            ],
          ),
          SizedBox(height: 3.h),

          // Text Color
          Text(
            'Text Color',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              _buildColorOption(Colors.white),
              SizedBox(width: 3.w),
              _buildColorOption(Colors.yellow),
              SizedBox(width: 3.w),
              _buildColorOption(Colors.red),
              SizedBox(width: 3.w),
              _buildColorOption(Colors.green),
              SizedBox(width: 3.w),
              _buildColorOption(Colors.blue),
            ],
          ),
          SizedBox(height: 3.h),

          // Background Color
          Text(
            'Background',
            style: AppTheme.lightTheme.textTheme.titleMedium,
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              _buildBackgroundOption(
                  Colors.black.withValues(alpha: 0.8), 'Dark'),
              SizedBox(width: 3.w),
              _buildBackgroundOption(Colors.transparent, 'None'),
              SizedBox(width: 3.w),
              _buildBackgroundOption(
                  Colors.white.withValues(alpha: 0.8), 'Light'),
            ],
          ),
          SizedBox(height: 4.h),

          // Apply Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onStyleChanged(TextStyle(
                  color: _textColor,
                  fontSize: _fontSize,
                  fontWeight: _fontWeight,
                ));
                widget.onBackgroundColorChanged(_backgroundColor);
                Navigator.pop(context);
              },
              child: Text('Apply Settings'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontWeightOption(String label, FontWeight weight) {
    final isSelected = _fontWeight == weight;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _fontWeight = weight;
          });
          _updateStyle();
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primaryContainer
                : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: weight,
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.onPrimaryContainer
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorOption(Color color) {
    final isSelected = _textColor == color;
    return GestureDetector(
      onTap: () {
        setState(() {
          _textColor = color;
        });
        _updateStyle();
      },
      child: Container(
        width: 12.w,
        height: 12.w,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline,
            width: isSelected ? 3 : 1,
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundOption(Color color, String label) {
    final isSelected = _backgroundColor == color;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _backgroundColor = color;
          });
          widget.onBackgroundColorChanged(color);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primaryContainer
                : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.onPrimaryContainer
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  void _updateStyle() {
    widget.onStyleChanged(TextStyle(
      color: _textColor,
      fontSize: _fontSize,
      fontWeight: _fontWeight,
    ));
  }
}
