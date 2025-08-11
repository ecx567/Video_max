import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

enum SortOption { name, dateModified, fileSize, duration }

enum SortOrder { ascending, descending }

class SortOptionsWidget extends StatelessWidget {
  final SortOption currentSortOption;
  final SortOrder currentSortOrder;
  final Function(SortOption, SortOrder) onSortChanged;

  const SortOptionsWidget({
    super.key,
    required this.currentSortOption,
    required this.currentSortOrder,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Ordenar por',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          _buildSortOption(
            context,
            colorScheme,
            SortOption.name,
            'Nombre',
            'sort_by_alpha',
          ),
          _buildSortOption(
            context,
            colorScheme,
            SortOption.dateModified,
            'Fecha de modificación',
            'access_time',
          ),
          _buildSortOption(
            context,
            colorScheme,
            SortOption.fileSize,
            'Tamaño de archivo',
            'storage',
          ),
          _buildSortOption(
            context,
            colorScheme,
            SortOption.duration,
            'Duración',
            'schedule',
          ),
          SizedBox(height: 2.h),
          Divider(color: colorScheme.outline.withValues(alpha: 0.2)),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildOrderOption(
                  context,
                  colorScheme,
                  SortOrder.ascending,
                  'Ascendente',
                  'arrow_upward',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildOrderOption(
                  context,
                  colorScheme,
                  SortOrder.descending,
                  'Descendente',
                  'arrow_downward',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    ColorScheme colorScheme,
    SortOption option,
    String title,
    String iconName,
  ) {
    final isSelected = currentSortOption == option;

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onSortChanged(option, currentSortOrder);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        margin: EdgeInsets.only(bottom: 1.h),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: isSelected
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
            ),
            if (isSelected)
              CustomIconWidget(
                iconName: 'check_circle',
                color: colorScheme.primary,
                size: 5.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderOption(
    BuildContext context,
    ColorScheme colorScheme,
    SortOrder order,
    String title,
    String iconName,
  ) {
    final isSelected = currentSortOrder == order;

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onSortChanged(currentSortOption, order);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
            SizedBox(height: 1.h),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
