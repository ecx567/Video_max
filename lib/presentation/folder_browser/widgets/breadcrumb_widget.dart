import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class BreadcrumbWidget extends StatelessWidget {
  final List<String> pathSegments;
  final Function(int) onSegmentTap;

  const BreadcrumbWidget({
    super.key,
    required this.pathSegments,
    required this.onSegmentTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 6.h,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'storage',
            color: colorScheme.primary,
            size: 5.w,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                children: _buildBreadcrumbItems(context, colorScheme),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBreadcrumbItems(
      BuildContext context, ColorScheme colorScheme) {
    List<Widget> items = [];

    for (int i = 0; i < pathSegments.length; i++) {
      final isLast = i == pathSegments.length - 1;
      final segment = pathSegments[i];

      // Add breadcrumb item
      items.add(
        InkWell(
          onTap: isLast
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onSegmentTap(i);
                },
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: isLast
                ? BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  )
                : null,
            child: Text(
              segment,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isLast
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.primary,
                    fontWeight: isLast ? FontWeight.w600 : FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );

      // Add separator if not last
      if (!isLast) {
        items.add(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: CustomIconWidget(
              iconName: 'chevron_right',
              color: colorScheme.onSurfaceVariant,
              size: 4.w,
            ),
          ),
        );
      }
    }

    return items;
  }
}
