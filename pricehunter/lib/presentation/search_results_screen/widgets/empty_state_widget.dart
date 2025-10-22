import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmptyStateWidget extends StatelessWidget {
  final String searchQuery;
  final VoidCallback? onRetrySearch;
  final VoidCallback? onCameraSearch;
  final VoidCallback? onBrowseCategories;

  const EmptyStateWidget({
    super.key,
    required this.searchQuery,
    this.onRetrySearch,
    this.onCameraSearch,
    this.onBrowseCategories,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.all(6.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 10.h),
          _buildIllustration(context, isDark),
          SizedBox(height: 4.h),
          _buildTitle(context, isDark),
          SizedBox(height: 2.h),
          _buildDescription(context, isDark),
          SizedBox(height: 4.h),
          _buildSuggestions(context, isDark),
          SizedBox(height: 4.h),
          _buildActionButtons(context, isDark),
        ],
      ),
    );
  }

  Widget _buildIllustration(BuildContext context, bool isDark) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.primaryDark.withValues(alpha: 0.1)
            : AppTheme.primaryLight.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CustomIconWidget(
          iconName: 'search_off',
          color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
          size: 20.w,
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context, bool isDark) {
    return Text(
      searchQuery.isNotEmpty
          ? "No results for \"$searchQuery\""
          : "No products found",
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.textHighEmphasisDark
                : AppTheme.textHighEmphasisLight,
          ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(BuildContext context, bool isDark) {
    return Text(
      searchQuery.isNotEmpty
          ? "We couldn't find any products matching your search. Try adjusting your search terms or browse our categories."
          : "Try searching for specific products or use our camera search to find what you're looking for.",
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: isDark
                ? AppTheme.textMediumEmphasisDark
                : AppTheme.textMediumEmphasisLight,
            height: 1.5,
          ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSuggestions(BuildContext context, bool isDark) {
    final List<String> suggestions = [
      "Check your spelling",
      "Try more general keywords",
      "Use fewer keywords",
      "Browse categories instead",
      "Try camera search",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Suggestions:",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
        ),
        SizedBox(height: 2.h),
        ...suggestions
            .map((suggestion) => Padding(
                  padding: EdgeInsets.only(bottom: 1.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 1.w),
                        width: 1.w,
                        height: 1.w,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          suggestion,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? AppTheme.textMediumEmphasisDark
                                        : AppTheme.textMediumEmphasisLight,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ))
            ,
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onCameraSearch,
            icon: CustomIconWidget(
              iconName: 'camera_alt',
              color: isDark ? Colors.black : Colors.white,
              size: 5.w,
            ),
            label: Text(
              "Try Camera Search",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isDark ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              foregroundColor: isDark ? Colors.black : Colors.white,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(height: 2.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onBrowseCategories,
            icon: CustomIconWidget(
              iconName: 'category',
              color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              size: 5.w,
            ),
            label: Text(
              "Browse Categories",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                width: 2,
              ),
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        if (searchQuery.isNotEmpty) ...[
          SizedBox(height: 2.h),
          TextButton.icon(
            onPressed: onRetrySearch,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: isDark
                  ? AppTheme.textMediumEmphasisDark
                  : AppTheme.textMediumEmphasisLight,
              size: 4.w,
            ),
            label: Text(
              "Retry Search",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isDark
                        ? AppTheme.textMediumEmphasisDark
                        : AppTheme.textMediumEmphasisLight,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}
