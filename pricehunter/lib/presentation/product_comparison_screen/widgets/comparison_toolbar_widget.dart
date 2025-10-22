import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ComparisonToolbarWidget extends StatelessWidget {
  final VoidCallback onAddProduct;
  final VoidCallback onRemoveProduct;
  final VoidCallback onShareComparison;
  final bool canRemove;
  final bool canAdd;

  const ComparisonToolbarWidget({
    super.key,
    required this.onAddProduct,
    required this.onRemoveProduct,
    required this.onShareComparison,
    this.canRemove = true,
    this.canAdd = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Add Product Button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canAdd ? onAddProduct : null,
                icon: CustomIconWidget(
                  iconName: 'add',
                  color: canAdd
                      ? AppTheme.lightTheme.primaryColor
                      : (isDark
                          ? AppTheme.textDisabledDark
                          : AppTheme.textDisabledLight),
                  size: 5.w,
                ),
                label: Text(
                  'Add Product',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: canAdd
                        ? AppTheme.lightTheme.primaryColor
                        : (isDark
                            ? AppTheme.textDisabledDark
                            : AppTheme.textDisabledLight),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  side: BorderSide(
                    color: canAdd
                        ? AppTheme.lightTheme.primaryColor
                        : (isDark
                            ? AppTheme.textDisabledDark
                            : AppTheme.textDisabledLight),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            SizedBox(width: 3.w),

            // Remove Product Button
            Container(
              decoration: BoxDecoration(
                color: canRemove
                    ? AppTheme.errorLight.withValues(alpha: 0.1)
                    : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: canRemove
                      ? AppTheme.errorLight
                      : (isDark
                          ? AppTheme.textDisabledDark
                          : AppTheme.textDisabledLight),
                  width: 2,
                ),
              ),
              child: IconButton(
                onPressed: canRemove ? onRemoveProduct : null,
                icon: CustomIconWidget(
                  iconName: 'delete',
                  color: canRemove
                      ? AppTheme.errorLight
                      : (isDark
                          ? AppTheme.textDisabledDark
                          : AppTheme.textDisabledLight),
                  size: 5.w,
                ),
                tooltip: 'Remove Current',
                style: IconButton.styleFrom(
                  padding: EdgeInsets.all(1.5.h),
                ),
              ),
            ),

            SizedBox(width: 3.w),

            // Share Button
            Container(
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.lightTheme.primaryColor,
                  width: 2,
                ),
              ),
              child: IconButton(
                onPressed: onShareComparison,
                icon: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 5.w,
                ),
                tooltip: 'Share Comparison',
                style: IconButton.styleFrom(
                  padding: EdgeInsets.all(1.5.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
