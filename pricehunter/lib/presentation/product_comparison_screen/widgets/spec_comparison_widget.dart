import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SpecComparisonWidget extends StatefulWidget {
  final List<Map<String, dynamic>> products;

  const SpecComparisonWidget({
    super.key,
    required this.products,
  });

  @override
  State<SpecComparisonWidget> createState() => _SpecComparisonWidgetState();
}

class _SpecComparisonWidgetState extends State<SpecComparisonWidget> {
  String _selectedCategory = 'display';

  final Map<String, String> _categories = {
    'display': 'Display',
    'performance': 'Performance',
    'camera': 'Camera',
    'battery': 'Battery',
  };

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Category Tabs
        Container(
          padding: EdgeInsets.all(2.w),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.entries.map((entry) {
                final isSelected = entry.key == _selectedCategory;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = entry.key;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 1.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.lightTheme.primaryColor
                          : (isDark
                              ? AppTheme.surfaceDark
                              : AppTheme.surfaceLight),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.lightTheme.primaryColor
                            : (isDark
                                ? AppTheme.outlineDark
                                : AppTheme.outlineLight),
                      ),
                    ),
                    child: Text(
                      entry.value,
                      style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppTheme.textHighEmphasisDark
                                : AppTheme.textHighEmphasisLight),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Comparison Table
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(4.w),
            child: Column(
              children: [
                // Product Headers
                _buildProductHeaders(isDark),
                SizedBox(height: 2.h),

                // Specification Rows
                ..._buildSpecificationRows(isDark),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductHeaders(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 25.w,
                  child: Text(
                    'Specification',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                  ),
                ),
                ...widget.products.map((product) {
                  return Expanded(
                    child: Text(
                      (product['name'] as String?)
                              ?.split(' ')
                              .take(2)
                              .join(' ') ??
                          'Product',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.primaryColor,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }),
              ],
            ),
          ),

          // Product Images Row
          Container(
            padding: EdgeInsets.all(3.w),
            child: Row(
              children: [
                SizedBox(width: 25.w),
                ...widget.products.map((product) {
                  return Expanded(
                    child: Container(
                      height: 15.w,
                      margin: EdgeInsets.symmetric(horizontal: 1.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: isDark
                            ? AppTheme.lightTheme.colorScheme.surface
                                .withValues(alpha: 0.1)
                            : AppTheme.lightTheme.colorScheme.surface,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CustomImageWidget(
                          imageUrl: (product["image"] as String?) ?? "",
                          width: double.infinity,
                          height: 15.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSpecificationRows(bool isDark) {
    final specs = _getSpecsForCategory(_selectedCategory);

    return specs.entries.map((entry) {
      final specName = entry.key;
      final specValues = entry.value;

      return Container(
        margin: EdgeInsets.only(bottom: 1.h),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
            width: 0.5,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(3.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 25.w,
                child: Text(
                  _formatSpecName(specName),
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppTheme.textMediumEmphasisDark
                        : AppTheme.textMediumEmphasisLight,
                  ),
                ),
              ),
              ...specValues.asMap().entries.map((valueEntry) {
                final index = valueEntry.key;
                final value = valueEntry.value;
                final isWinner = _isWinnerSpec(specName, value, specValues);

                return Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 1.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: isWinner
                          ? AppTheme.successLight.withValues(alpha: 0.1)
                          : null,
                      borderRadius: BorderRadius.circular(6),
                      border: isWinner
                          ? Border.all(
                              color:
                                  AppTheme.successLight.withValues(alpha: 0.3),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Text(
                      value,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        fontWeight:
                            isWinner ? FontWeight.w600 : FontWeight.w400,
                        color: isWinner
                            ? AppTheme.successLight
                            : (isDark
                                ? AppTheme.textHighEmphasisDark
                                : AppTheme.textHighEmphasisLight),
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }).toList();
  }

  Map<String, List<String>> _getSpecsForCategory(String category) {
    final Map<String, List<String>> specs = {};

    for (final product in widget.products) {
      final productSpecs =
          product['specifications'] as Map<String, dynamic>? ?? {};
      final categorySpecs =
          productSpecs[category] as Map<String, dynamic>? ?? {};

      for (final specEntry in categorySpecs.entries) {
        final specName = specEntry.key;
        final specValue = specEntry.value?.toString() ?? 'N/A';

        if (!specs.containsKey(specName)) {
          specs[specName] = [];
        }
      }
    }

    // Fill in all values for each spec
    for (final specName in specs.keys) {
      specs[specName] = widget.products.map((product) {
        final productSpecs =
            product['specifications'] as Map<String, dynamic>? ?? {};
        final categorySpecs =
            productSpecs[category] as Map<String, dynamic>? ?? {};
        return categorySpecs[specName]?.toString() ?? 'N/A';
      }).toList();
    }

    return specs;
  }

  String _formatSpecName(String specName) {
    return specName
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) =>
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
        .join(' ');
  }

  bool _isWinnerSpec(String specName, String value, List<String> allValues) {
    if (value == 'N/A') return false;

    // Simple comparison logic - in real app, this would be more sophisticated
    switch (specName.toLowerCase()) {
      case 'screen_size':
      case 'ram':
      case 'storage':
      case 'main_camera':
      case 'capacity':
      case 'fast_charging':
      case 'brightness':
        return _isHighestNumericValue(value, allValues);
      case 'refresh_rate':
        return value.contains('120Hz');
      default:
        return false;
    }
  }

  bool _isHighestNumericValue(String value, List<String> allValues) {
    final numericValues = allValues
        .where((v) => v != 'N/A')
        .map((v) => _extractNumericValue(v))
        .where((n) => n != null)
        .cast<double>()
        .toList();

    if (numericValues.isEmpty) return false;

    final currentValue = _extractNumericValue(value);
    if (currentValue == null) return false;

    return currentValue == numericValues.reduce((a, b) => a > b ? a : b);
  }

  double? _extractNumericValue(String value) {
    final regex = RegExp(r'(\d+(?:\.\d+)?)');
    final match = regex.firstMatch(value);
    if (match != null) {
      return double.tryParse(match.group(1)!);
    }
    return null;
  }
}
