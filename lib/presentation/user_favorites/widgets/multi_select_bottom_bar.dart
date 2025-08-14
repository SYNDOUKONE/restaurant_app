import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MultiSelectBottomBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onRemoveSelected;
  final VoidCallback onShareList;
  final VoidCallback onExportList;
  final VoidCallback onCancel;

  const MultiSelectBottomBar({
    Key? key,
    required this.selectedCount,
    required this.onRemoveSelected,
    required this.onShareList,
    required this.onExportList,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  "$selectedCount sélectionné${selectedCount > 1 ? 's' : ''}",
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onCancel,
                  child: Text(
                    "Annuler",
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: selectedCount > 0 ? onRemoveSelected : null,
                    icon: CustomIconWidget(
                      iconName: 'delete_outline',
                      color: selectedCount > 0
                          ? Colors.red
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 18,
                    ),
                    label: Text(
                      "Supprimer",
                      style: TextStyle(
                        color: selectedCount > 0
                            ? Colors.red
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: selectedCount > 0
                            ? Colors.red
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: selectedCount > 0 ? onShareList : null,
                    icon: CustomIconWidget(
                      iconName: 'share',
                      color: selectedCount > 0
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 18,
                    ),
                    label: Text(
                      "Partager",
                      style: TextStyle(
                        color: selectedCount > 0
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: selectedCount > 0
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: selectedCount > 0 ? onExportList : null,
                    icon: CustomIconWidget(
                      iconName: 'download',
                      color: selectedCount > 0
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 18,
                    ),
                    label: Text(
                      "Exporter",
                      style: TextStyle(
                        color: selectedCount > 0
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: selectedCount > 0
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
