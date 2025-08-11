import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MultiSelectToolbar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback? onSelectAll;
  final VoidCallback? onDeselectAll;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;
  final VoidCallback? onMerge;
  final VoidCallback? onCancel;
  final bool isAllSelected;

  const MultiSelectToolbar({
    super.key,
    required this.selectedCount,
    this.onSelectAll,
    this.onDeselectAll,
    this.onDelete,
    this.onShare,
    this.onMerge,
    this.onCancel,
    this.isAllSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            children: [
              // Cancel button
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onCancel?.call();
                },
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                  size: 24,
                ),
              ),

              SizedBox(width: 2.w),

              // Selected count
              Expanded(
                child: Text(
                  selectedCount == 1
                      ? '$selectedCount lista seleccionada'
                      : '$selectedCount listas seleccionadas',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Select/Deselect all button
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (isAllSelected) {
                    onDeselectAll?.call();
                  } else {
                    onSelectAll?.call();
                  }
                },
                icon: CustomIconWidget(
                  iconName: isAllSelected ? 'deselect' : 'select_all',
                  color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                  size: 24,
                ),
                tooltip:
                    isAllSelected ? 'Deseleccionar todo' : 'Seleccionar todo',
              ),

              // Share button
              if (selectedCount > 0)
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onShare?.call();
                  },
                  icon: CustomIconWidget(
                    iconName: 'share',
                    color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    size: 24,
                  ),
                  tooltip: 'Compartir',
                ),

              // Merge button (only show if multiple selected)
              if (selectedCount > 1)
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onMerge?.call();
                  },
                  icon: CustomIconWidget(
                    iconName: 'merge',
                    color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    size: 24,
                  ),
                  tooltip: 'Combinar listas',
                ),

              // Delete button
              if (selectedCount > 0)
                IconButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _showDeleteConfirmation(context);
                  },
                  icon: CustomIconWidget(
                    iconName: 'delete',
                    color: AppTheme.lightTheme.colorScheme.error,
                    size: 24,
                  ),
                  tooltip: 'Eliminar',
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Eliminar Listas de Reproducción',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          selectedCount == 1
              ? '¿Estás seguro de que quieres eliminar la lista de reproducción seleccionada?'
              : '¿Estás seguro de que quieres eliminar las $selectedCount listas de reproducción seleccionadas?',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
              foregroundColor: AppTheme.lightTheme.colorScheme.onError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
