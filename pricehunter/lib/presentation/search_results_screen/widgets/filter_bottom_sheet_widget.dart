import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterBottomSheetWidget extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final Function(Map<String, dynamic>) onFiltersChanged;

  const FilterBottomSheetWidget({
    super.key,
    required this.currentFilters,
    required this.onFiltersChanged,
  });

  @override
  State<FilterBottomSheetWidget> createState() =>
      _FilterBottomSheetWidgetState();
}

class _FilterBottomSheetWidgetState extends State<FilterBottomSheetWidget> {
  late Map<String, dynamic> _filters;
  RangeValues _priceRange = const RangeValues(0, 10000);
  List<String> _selectedStores = [];
  List<String> _selectedCategories = [];
  bool _inStockOnly = false;

  final List<String> _availableStores = [
    'Jumia',
    'Avito',
    'Amazon',
    'AliExpress'
  ];
  final List<String> _availableCategories = [
    'Smartphones',
    'Laptops',
    'Tablets',
    'Headphones',
    'Cameras',
    'Gaming',
    'Accessories',
    'Smart Home'
  ];

  @override
  void initState() {
    super.initState();
    _filters = Map<String, dynamic>.from(widget.currentFilters);
    _initializeFilters();
  }

  void _initializeFilters() {
    _priceRange = RangeValues(
      (_filters['minPrice'] as double?) ?? 0,
      (_filters['maxPrice'] as double?) ?? 10000,
    );
    _selectedStores = List<String>.from((_filters['stores'] as List?) ?? []);
    _selectedCategories =
        List<String>.from((_filters['categories'] as List?) ?? []);
    _inStockOnly = (_filters['inStockOnly'] as bool?) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(context, isDark),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPriceRangeSection(context, isDark),
                  SizedBox(height: 3.h),
                  _buildStoreSection(context, isDark),
                  SizedBox(height: 3.h),
                  _buildCategorySection(context, isDark),
                  SizedBox(height: 3.h),
                  _buildAvailabilitySection(context, isDark),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),
          _buildActionButtons(context, isDark),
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
            "Filters",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _clearAllFilters,
            child: Text(
              "Clear All",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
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

  Widget _buildPriceRangeSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Price Range",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
        ),
        SizedBox(height: 2.h),
        RangeSlider(
          values: _priceRange,
          min: 0,
          max: 10000,
          divisions: 100,
          labels: RangeLabels(
            "\$${_priceRange.start.round()}",
            "\$${_priceRange.end.round()}",
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _priceRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "\$${_priceRange.start.round()}",
              style: AppTheme.priceTextStyle(
                isLight: !isDark,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "\$${_priceRange.end.round()}",
              style: AppTheme.priceTextStyle(
                isLight: !isDark,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStoreSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Stores",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _availableStores.map((store) {
            final bool isSelected = _selectedStores.contains(store);
            return FilterChip(
              label: Text(store),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  if (selected) {
                    _selectedStores.add(store);
                  } else {
                    _selectedStores.remove(store);
                  }
                });
              },
              backgroundColor:
                  isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              selectedColor: isDark
                  ? AppTheme.primaryDark.withValues(alpha: 0.2)
                  : AppTheme.primaryLight.withValues(alpha: 0.2),
              checkmarkColor:
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? (isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight)
                        : (isDark
                            ? AppTheme.textMediumEmphasisDark
                            : AppTheme.textMediumEmphasisLight),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Categories",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _availableCategories.map((category) {
            final bool isSelected = _selectedCategories.contains(category);
            return FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  if (selected) {
                    _selectedCategories.add(category);
                  } else {
                    _selectedCategories.remove(category);
                  }
                });
              },
              backgroundColor:
                  isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              selectedColor: isDark
                  ? AppTheme.primaryDark.withValues(alpha: 0.2)
                  : AppTheme.primaryLight.withValues(alpha: 0.2),
              checkmarkColor:
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? (isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight)
                        : (isDark
                            ? AppTheme.textMediumEmphasisDark
                            : AppTheme.textMediumEmphasisLight),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAvailabilitySection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Availability",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textHighEmphasisDark
                    : AppTheme.textHighEmphasisLight,
              ),
        ),
        SizedBox(height: 1.h),
        SwitchListTile(
          title: Text(
            "In Stock Only",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                ),
          ),
          value: _inStockOnly,
          onChanged: (bool value) {
            setState(() {
              _inStockOnly = value;
            });
          },
          activeColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _clearAllFilters,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                side: BorderSide(
                  color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
                ),
              ),
              child: Text(
                "Reset",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isDark
                          ? AppTheme.textHighEmphasisDark
                          : AppTheme.textHighEmphasisLight,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: EdgeInsets.symmetric(vertical: 2.h),
              ),
              child: Text(
                "Apply Filters",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isDark ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 10000);
      _selectedStores.clear();
      _selectedCategories.clear();
      _inStockOnly = false;
    });
  }

  void _applyFilters() {
    final Map<String, dynamic> filters = {
      'minPrice': _priceRange.start,
      'maxPrice': _priceRange.end,
      'stores': _selectedStores,
      'categories': _selectedCategories,
      'inStockOnly': _inStockOnly,
    };

    widget.onFiltersChanged(filters);
    Navigator.pop(context);
  }
}
