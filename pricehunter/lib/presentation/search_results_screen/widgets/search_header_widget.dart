import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchHeaderWidget extends StatelessWidget {
  final String searchQuery;
  final int resultsCount;
  final VoidCallback? onBackPressed;
  final VoidCallback? onFilterPressed;
  final VoidCallback? onSortPressed;
  final VoidCallback? onSearchPressed;

  const SearchHeaderWidget({
    super.key,
    required this.searchQuery,
    required this.resultsCount,
    this.onBackPressed,
    this.onFilterPressed,
    this.onSortPressed,
    this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 2.h),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildTopRow(context, isDark),
            SizedBox(height: 2.h),
            _buildSearchBar(context, isDark),
            SizedBox(height: 1.h),
            _buildResultsInfo(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow(BuildContext context, bool isDark) {
    return Row(
      children: [
        IconButton(
          onPressed: onBackPressed,
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: isDark
                ? AppTheme.textHighEmphasisDark
                : AppTheme.textHighEmphasisLight,
            size: 6.w,
          ),
          style: IconButton.styleFrom(
            backgroundColor: isDark
                ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.1)
                : AppTheme.lightTheme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onFilterPressed,
          icon: CustomIconWidget(
            iconName: 'filter_list',
            color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            size: 6.w,
          ),
          style: IconButton.styleFrom(
            backgroundColor: isDark
                ? AppTheme.primaryDark.withValues(alpha: 0.1)
                : AppTheme.primaryLight.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        SizedBox(width: 2.w),
        IconButton(
          onPressed: onSortPressed,
          icon: CustomIconWidget(
            iconName: 'sort',
            color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            size: 6.w,
          ),
          style: IconButton.styleFrom(
            backgroundColor: isDark
                ? AppTheme.primaryDark.withValues(alpha: 0.1)
                : AppTheme.primaryLight.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: onSearchPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'search',
              color: isDark
                  ? AppTheme.textMediumEmphasisDark
                  : AppTheme.textMediumEmphasisLight,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                searchQuery.isNotEmpty ? searchQuery : "Search for products...",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: searchQuery.isNotEmpty
                          ? (isDark
                              ? AppTheme.textHighEmphasisDark
                              : AppTheme.textHighEmphasisLight)
                          : (isDark
                              ? AppTheme.textMediumEmphasisDark
                              : AppTheme.textMediumEmphasisLight),
                      fontWeight: searchQuery.isNotEmpty
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (searchQuery.isNotEmpty) ...[
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: () {
                  // Clear search
                },
                child: CustomIconWidget(
                  iconName: 'close',
                  color: isDark
                      ? AppTheme.textMediumEmphasisDark
                      : AppTheme.textMediumEmphasisLight,
                  size: 4.w,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsInfo(BuildContext context, bool isDark) {
    return Row(
      children: [
        Text(
          "$resultsCount results found",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppTheme.textMediumEmphasisDark
                    : AppTheme.textMediumEmphasisLight,
                fontWeight: FontWeight.w500,
              ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.successDark.withValues(alpha: 0.1)
                : AppTheme.successLight.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: 'trending_down',
                color: isDark ? AppTheme.successDark : AppTheme.successLight,
                size: 3.w,
              ),
              SizedBox(width: 1.w),
              Text(
                "Best prices",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color:
                          isDark ? AppTheme.successDark : AppTheme.successLight,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
