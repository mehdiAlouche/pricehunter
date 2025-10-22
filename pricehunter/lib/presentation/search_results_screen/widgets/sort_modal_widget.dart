import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SortModalWidget extends StatelessWidget {
  final String currentSort;
  final Function(String) onSortChanged;

  const SortModalWidget({
    super.key,
    required this.currentSort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> sortOptions = [
      {
        'key': 'relevance',
        'title': 'Relevance',
        'subtitle': 'Best match for your search',
        'icon': 'star',
      },
      {
        'key': 'price_low_high',
        'title': 'Price: Low to High',
        'subtitle': 'Cheapest products first',
        'icon': 'trending_up',
      },
      {
        'key': 'price_high_low',
        'title': 'Price: High to Low',
        'subtitle': 'Most expensive products first',
        'icon': 'trending_down',
      },
      {
        'key': 'store_availability',
        'title': 'Store Availability',
        'subtitle': 'Most available products first',
        'icon': 'store',
      },
      {
        'key': 'user_rating',
        'title': 'User Rating',
        'subtitle': 'Highest rated products first',
        'icon': 'star_rate',
      },
      {
        'key': 'newest',
        'title': 'Newest First',
        'subtitle': 'Recently added products',
        'icon': 'new_releases',
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, isDark),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              itemCount: sortOptions.length,
              separatorBuilder: (context, index) => Divider(
                color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final option = sortOptions[index];
                final bool isSelected =
                    currentSort == (option['key'] as String);

                return ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                  leading: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isDark
                              ? AppTheme.primaryDark.withValues(alpha: 0.2)
                              : AppTheme.primaryLight.withValues(alpha: 0.2))
                          : (isDark
                              ? AppTheme.surfaceDark
                              : AppTheme.surfaceLight),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? (isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight)
                            : (isDark
                                ? AppTheme.outlineDark
                                : AppTheme.outlineLight),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: CustomIconWidget(
                      iconName: option['icon'] as String,
                      color: isSelected
                          ? (isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight)
                          : (isDark
                              ? AppTheme.textMediumEmphasisDark
                              : AppTheme.textMediumEmphasisLight),
                      size: 5.w,
                    ),
                  ),
                  title: Text(
                    option['title'] as String,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? (isDark
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryLight)
                              : (isDark
                                  ? AppTheme.textHighEmphasisDark
                                  : AppTheme.textHighEmphasisLight),
                        ),
                  ),
                  subtitle: Text(
                    option['subtitle'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppTheme.textMediumEmphasisDark
                              : AppTheme.textMediumEmphasisLight,
                        ),
                  ),
                  trailing: isSelected
                      ? CustomIconWidget(
                          iconName: 'check_circle',
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                          size: 6.w,
                        )
                      : null,
                  onTap: () {
                    onSortChanged(option['key'] as String);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            "Sort by",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: CustomIconWidget(
              iconName: 'close',
              color: isDark
                  ? AppTheme.textHighEmphasisDark
                  : AppTheme.textHighEmphasisLight,
              size: 6.w,
            ),
          ),
        ],
      ),
    );
  }
}
