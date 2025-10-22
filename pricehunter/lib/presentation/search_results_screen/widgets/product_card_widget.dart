import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProductCardWidget extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onShare;
  final VoidCallback? onPriceAlert;

  const ProductCardWidget({
    super.key,
    required this.product,
    this.onTap,
    this.onLongPress,
    this.onFavoriteToggle,
    this.onShare,
    this.onPriceAlert,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(context, isDark),
            _buildProductInfo(context, isDark),
            _buildStoreInfo(context, isDark),
            _buildActionButtons(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context, bool isDark) {
    return Container(
      height: 20.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        color: isDark
            ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.1)
            : AppTheme.lightTheme.colorScheme.surface,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: Stack(
          children: [
            CustomImageWidget(
              imageUrl: (product["image"] as String?) ?? "",
              width: double.infinity,
              height: 20.h,
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 2.w,
              right: 2.w,
              child: GestureDetector(
                onTap: onFavoriteToggle,
                child: Container(
                  padding: EdgeInsets.all(1.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: (product["isFavorite"] as bool?) == true
                        ? 'favorite'
                        : 'favorite_border',
                    color: (product["isFavorite"] as bool?) == true
                        ? Colors.red
                        : Colors.grey[600]!,
                    size: 5.w,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (product["name"] as String?) ?? "Product Name",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Text(
                (product["priceRange"] as String?) ?? "\$0 - \$0",
                style: AppTheme.priceTextStyle(
                  isLight: !isDark,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                ),
              ),
              const Spacer(),
              if ((product["originalPrice"] as String?) != null) ...[
                Text(
                  (product["originalPrice"] as String?) ?? "",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: isDark
                            ? AppTheme.textMediumEmphasisDark
                            : AppTheme.textMediumEmphasisLight,
                      ),
                ),
                SizedBox(width: 2.w),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppTheme.successDark : AppTheme.successLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    (product["discount"] as String?) ?? "0%",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInfo(BuildContext context, bool isDark) {
    final List<dynamic> stores = (product["stores"] as List<dynamic>?) ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Available at:",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppTheme.textMediumEmphasisDark
                      : AppTheme.textMediumEmphasisLight,
                ),
          ),
          SizedBox(height: 0.5.h),
          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: stores.map<Widget>((store) {
              final storeMap = store as Map<String, dynamic>;
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getStoreColor(storeMap["name"] as String? ?? "")
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _getStoreColor(storeMap["name"] as String? ?? ""),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: 'store',
                      color: _getStoreColor(storeMap["name"] as String? ?? ""),
                      size: 3.w,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      storeMap["name"] as String? ?? "Store",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: _getStoreColor(
                                storeMap["name"] as String? ?? ""),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      storeMap["price"] as String? ?? "\$0",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: _getStoreColor(
                                storeMap["name"] as String? ?? ""),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(3.w),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Navigate to comparison view
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Compare",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isDark ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
          SizedBox(width: 2.w),
          IconButton(
            onPressed: onShare,
            icon: CustomIconWidget(
              iconName: 'share',
              color: isDark
                  ? AppTheme.textHighEmphasisDark
                  : AppTheme.textHighEmphasisLight,
              size: 5.w,
            ),
            style: IconButton.styleFrom(
              backgroundColor: isDark
                  ? AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.1)
                  : AppTheme.lightTheme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          SizedBox(width: 1.w),
          IconButton(
            onPressed: onPriceAlert,
            icon: CustomIconWidget(
              iconName: 'notifications',
              color: isDark ? AppTheme.warningDark : AppTheme.warningLight,
              size: 5.w,
            ),
            style: IconButton.styleFrom(
              backgroundColor: isDark
                  ? AppTheme.warningDark.withValues(alpha: 0.1)
                  : AppTheme.warningLight.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStoreColor(String storeName) {
    switch (storeName.toLowerCase()) {
      case 'jumia':
        return const Color(0xFFFF6600);
      case 'avito':
        return const Color(0xFF00A859);
      default:
        return Colors.blue;
    }
  }
}
