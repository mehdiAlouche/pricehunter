import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';

class ComparisonCardWidget extends StatelessWidget {
  final Map<String, dynamic> product;
  final bool isActive;
  final VoidCallback? onProductTap;

  const ComparisonCardWidget({
    super.key,
    required this.product,
    this.isActive = false,
    this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: isActive
            ? Border.all(
                color: AppTheme.lightTheme.primaryColor,
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: isActive ? 12 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductHeader(context, isDark),
            SizedBox(height: 3.h),
            _buildKeySpecifications(context, isDark),
            SizedBox(height: 3.h),
            _buildStoreSection(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildProductHeader(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: onProductTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            height: 25.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark
                  ? AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.1)
                  : AppTheme.lightTheme.colorScheme.surface,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageWidget(
                imageUrl: (product["image"] as String?) ?? "",
                width: double.infinity,
                height: 25.h,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 2.h),

          // Product Name and Brand
          Text(
            (product["name"] as String?) ?? "Product Name",
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppTheme.textHighEmphasisDark
                  : AppTheme.textHighEmphasisLight,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 1.h),

          // Brand and Rating
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color:
                      AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  (product["brand"] as String?) ?? "Brand",
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.lightTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              CustomIconWidget(
                iconName: 'star',
                color: Colors.amber,
                size: 4.w,
              ),
              SizedBox(width: 1.w),
              Text(
                "${(product["rating"] as num?)?.toStringAsFixed(1) ?? "0.0"} (${product["reviewCount"] ?? 0})",
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppTheme.textMediumEmphasisDark
                      : AppTheme.textMediumEmphasisLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeySpecifications(BuildContext context, bool isDark) {
    final specs = product["specifications"] as Map<String, dynamic>? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Specifications',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.textHighEmphasisDark
                : AppTheme.textHighEmphasisLight,
          ),
        ),
        SizedBox(height: 2.h),
        _buildSpecRow(
            'Display', specs['display']?['screen_size'] ?? 'N/A', isDark),
        _buildSpecRow(
            'Processor', specs['performance']?['processor'] ?? 'N/A', isDark),
        _buildSpecRow('RAM', specs['performance']?['ram'] ?? 'N/A', isDark),
        _buildSpecRow(
            'Storage', specs['performance']?['storage'] ?? 'N/A', isDark),
        _buildSpecRow(
            'Main Camera', specs['camera']?['main_camera'] ?? 'N/A', isDark),
        _buildSpecRow(
            'Battery', specs['battery']?['capacity'] ?? 'N/A', isDark),
      ],
    );
  }

  Widget _buildSpecRow(String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppTheme.textMediumEmphasisDark
                    : AppTheme.textMediumEmphasisLight,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreSection(BuildContext context, bool isDark) {
    final stores = (product["stores"] as List<dynamic>?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Stores',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.textHighEmphasisDark
                : AppTheme.textHighEmphasisLight,
          ),
        ),
        SizedBox(height: 2.h),
        ...stores.map<Widget>((store) {
          final storeMap = store as Map<String, dynamic>;
          return _buildStoreCard(context, storeMap, isDark);
        }),
      ],
    );
  }

  Widget _buildStoreCard(
      BuildContext context, Map<String, dynamic> store, bool isDark) {
    final bool isAvailable = (store["availability"] as bool?) ?? false;
    final String? originalPrice = store["originalPrice"] as String?;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.05)
            : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppTheme.outlineDark.withValues(alpha: 0.3)
              : AppTheme.outlineLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getStoreColor(store["storeName"] as String? ?? "")
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  store["storeName"] as String? ?? "Store",
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: _getStoreColor(store["storeName"] as String? ?? ""),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppTheme.successLight.withValues(alpha: 0.1)
                      : AppTheme.errorLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isAvailable ? 'Available' : 'Out of Stock',
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: isAvailable
                        ? AppTheme.successLight
                        : AppTheme.errorLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Text(
                store["price"] as String? ?? "\$0",
                style: AppTheme.priceTextStyle(
                  isLight: !isDark,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
              if (originalPrice != null) ...[
                SizedBox(width: 2.w),
                Text(
                  originalPrice,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: isDark
                        ? AppTheme.textMediumEmphasisDark
                        : AppTheme.textMediumEmphasisLight,
                  ),
                ),
              ],
            ],
          ),
          if (isAvailable) ...[
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _launchStore(store["purchaseUrl"] as String?),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _getStoreColor(store["storeName"] as String? ?? ""),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'shopping_cart',
                      color: Colors.white,
                      size: 4.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Buy Now',
                      style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
      case 'techstore':
        return const Color(0xFF2196F3);
      default:
        return AppTheme.lightTheme.primaryColor;
    }
  }

  void _launchStore(String? url) {
    if (url == null) return;

    HapticFeedback.lightImpact();

    try {
      launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      // Handle error silently or show toast
    }
  }
}
