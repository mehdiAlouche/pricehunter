import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/api_service.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/product_card_widget.dart';
import './widgets/search_header_widget.dart';
import './widgets/sort_modal_widget.dart';

class SearchResultsScreen extends StatefulWidget {
  final String? initialQuery;
  
  const SearchResultsScreen({super.key, this.initialQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = "iPhone 15 Pro";
  String _currentSort = "price_low";
  Map<String, dynamic> _currentFilters = {};
  bool _isLoading = false;
  bool _isLoadingMore = false;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  int _totalResults = 0;
  List<String> _stores = [];

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery ?? "iPhone"; // Use passed query or default
    _performSearch(_searchQuery);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Perform search using Tavily API
  Future<void> _performSearch(String query, {bool useCache = true}) async {
    setState(() {
      _isLoading = true;
      _searchQuery = query;
    });

    try {
      print('🔍 Searching for: $query');
      
      final results = await ApiService().searchProducts(
        query: query,
        minPrice: _currentFilters['minPrice'],
        maxPrice: _currentFilters['maxPrice'],
        stores: _currentFilters['stores'],
        useCache: useCache,
      );

      setState(() {
        // Transform API products to UI format
        final apiProducts = results['products'] as List<dynamic>? ?? [];
        print('📦 Raw API products count: ${apiProducts.length}');
        
        if (apiProducts.isNotEmpty) {
          final firstProduct = apiProducts[0] as Map<String, dynamic>;
          print('📦 First product imageUrl: ${firstProduct['imageUrl'] ?? 'NO IMAGE'}');
        }
        
        _products = _transformApiProducts(apiProducts);
        _filteredProducts = _products;
        _totalResults = results['totalResults'] ?? 0;
        _stores = (results['stores'] as List<dynamic>?)
                ?.map((s) => s.toString())
                .toList() ??
            [];
        _isLoading = false;
      });

      print('✅ Search complete: $_totalResults products from ${_stores.length} stores');
      if (_products.isNotEmpty) {
        print('🖼️ First UI product image: ${_products[0]['image'] ?? 'NO IMAGE'}');
      }
    } catch (e) {
      print('❌ Search failed: $e');
      setState(() {
        _products = [];
        _filteredProducts = [];
        _isLoading = false;
      });
      
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Search failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Transform API products to UI format
  List<Map<String, dynamic>> _transformApiProducts(List<dynamic> apiProducts) {
    print('🔄 Transforming ${apiProducts.length} API products to UI format');
    
    // Group products by name to show all stores for each product
    // Also keep track of the first imageUrl for each product
    final Map<String, Map<String, dynamic>> productGroups = {};
    
    for (var product in apiProducts) {
      final productMap = product as Map<String, dynamic>;
      final name = productMap['name'] as String;
      final price = productMap['price'] as num;
      final currency = productMap['currency'] as String? ?? 'MAD';
      final store = productMap['store'] as String;
      final url = productMap['url'] as String? ?? '';
      final imageUrl = productMap['imageUrl'] as String? ?? '';
      final availability = productMap['availability'] as bool? ?? true;
      
      print('   Product: $name');
      print('   ImageURL: ${imageUrl.isEmpty ? "EMPTY" : imageUrl.substring(0, imageUrl.length > 50 ? 50 : imageUrl.length)}...');
      
      if (!productGroups.containsKey(name)) {
        productGroups[name] = {
          'imageUrl': imageUrl, // Store first image found
          'stores': <Map<String, dynamic>>[]
        };
      }
      
      (productGroups[name]!['stores'] as List<Map<String, dynamic>>).add({
        'name': store,
        'price': '$price $currency',
        'availability': availability ? 'In Stock' : 'Out of Stock',
        'url': url,
        'priceValue': price,
      });
    }
    
    // Convert grouped products to UI format
    final List<Map<String, dynamic>> uiProducts = [];
    int id = 1;
    
    productGroups.forEach((productName, data) {
      final stores = data['stores'] as List<Map<String, dynamic>>;
      final imageUrl = data['imageUrl'] as String;
      
      stores.sort((a, b) => (a['priceValue'] as num).compareTo(b['priceValue'] as num));
      
      final minPrice = stores.first['priceValue'] as num;
      final maxPrice = stores.last['priceValue'] as num;
      final currency = stores.first['price'].toString().split(' ').last;
      
      final uiProduct = {
        'id': id++,
        'name': productName,
        'image': imageUrl, // Now using image from API!
        'priceRange': minPrice == maxPrice 
            ? '$minPrice $currency'
            : '$minPrice - $maxPrice $currency',
        'stores': stores,
        'isFavorite': false,
        'inStock': stores.any((s) => s['availability'] == 'In Stock'),
      };
      
      print('✅ UI Product created:');
      print('   Name: $productName');
      print('   Image: ${imageUrl.isEmpty ? "EMPTY" : imageUrl.substring(0, imageUrl.length > 50 ? 50 : imageUrl.length)}...');
      
      uiProducts.add(uiProduct);
    });
    
    print('🎯 Total UI products created: ${uiProducts.length}');
    return uiProducts;
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreProducts();
    }
  }

  void _loadMoreProducts() {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading more products
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    });
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(_products);

    // Apply filters
    if (_currentFilters.isNotEmpty) {
      // Price range filter
      if (_currentFilters['minPrice'] != null &&
          _currentFilters['maxPrice'] != null) {
        filtered = filtered.where((product) {
          final priceRange = product['priceRange'] as String;
          final prices =
              priceRange.replaceAll('\$', '').replaceAll(',', '').split(' - ');
          if (prices.length == 2) {
            final minPrice = double.tryParse(prices[0]) ?? 0;
            final maxPrice = double.tryParse(prices[1]) ?? 0;
            return minPrice >= (_currentFilters['minPrice'] as double) &&
                maxPrice <= (_currentFilters['maxPrice'] as double);
          }
          return true;
        }).toList();
      }

      // Store filter
      if ((_currentFilters['stores'] as List?)?.isNotEmpty == true) {
        final selectedStores = _currentFilters['stores'] as List<String>;
        filtered = filtered.where((product) {
          final stores = product['stores'] as List<dynamic>;
          return stores.any((store) =>
              selectedStores.contains((store as Map<String, dynamic>)['name']));
        }).toList();
      }

      // Category filter
      if ((_currentFilters['categories'] as List?)?.isNotEmpty == true) {
        final selectedCategories =
            _currentFilters['categories'] as List<String>;
        filtered = filtered.where((product) {
          return selectedCategories.contains(product['category']);
        }).toList();
      }

      // In stock filter
      if ((_currentFilters['inStockOnly'] as bool?) == true) {
        filtered =
            filtered.where((product) => product['inStock'] == true).toList();
      }
    }

    // Apply sorting
    switch (_currentSort) {
      case 'price_low_high':
        filtered.sort((a, b) {
          final aPrice = _extractMinPrice(a['priceRange'] as String);
          final bPrice = _extractMinPrice(b['priceRange'] as String);
          return aPrice.compareTo(bPrice);
        });
        break;
      case 'price_high_low':
        filtered.sort((a, b) {
          final aPrice = _extractMaxPrice(a['priceRange'] as String);
          final bPrice = _extractMaxPrice(b['priceRange'] as String);
          return bPrice.compareTo(aPrice);
        });
        break;
      case 'user_rating':
        filtered.sort(
            (a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
        break;
      case 'newest':
        // Keep original order for newest
        break;
      case 'store_availability':
        filtered.sort((a, b) {
          final aStores = (a['stores'] as List).length;
          final bStores = (b['stores'] as List).length;
          return bStores.compareTo(aStores);
        });
        break;
      default: // relevance
        // Keep original order for relevance
        break;
    }

    setState(() {
      _filteredProducts = filtered;
    });
  }

  double _extractMinPrice(String priceRange) {
    final prices =
        priceRange.replaceAll('\$', '').replaceAll(',', '').split(' - ');
    return double.tryParse(prices[0]) ?? 0;
  }

  double _extractMaxPrice(String priceRange) {
    final prices =
        priceRange.replaceAll('\$', '').replaceAll(',', '').split(' - ');
    return double.tryParse(prices.length > 1 ? prices[1] : prices[0]) ?? 0;
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        currentFilters: _currentFilters,
        onFiltersChanged: (filters) {
          setState(() {
            _currentFilters = filters;
          });
          _applyFiltersAndSort();
        },
      ),
    );
  }

  void _showSortModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SortModalWidget(
        currentSort: _currentSort,
        onSortChanged: (sort) {
          setState(() {
            _currentSort = sort;
          });
          _applyFiltersAndSort();
        },
      ),
    );
  }

  void _showSearchDialog() {
    final TextEditingController searchController =
        TextEditingController(text: _searchQuery);

    showDialog(
      context: context,
      builder: (context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        
        return AlertDialog(
          backgroundColor:
              isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          title: Text(
            'Search Products',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                ),
          ),
          content: TextField(
            controller: searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter product name...',
              prefixIcon: Icon(
                Icons.search,
                color: isDark
                    ? AppTheme.textMediumEmphasisDark
                    : AppTheme.textMediumEmphasisLight,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  width: 2,
                ),
              ),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                _performSearch(value.trim(), useCache: false);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.textMediumEmphasisDark
                      : AppTheme.textMediumEmphasisLight,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (searchController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _performSearch(searchController.text.trim(), useCache: false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Search'),
            ),
          ],
        );
      },
    );
  }

  void _toggleFavorite(int productId) {
    setState(() {
      final productIndex = _products.indexWhere((p) => p['id'] == productId);
      if (productIndex != -1) {
        _products[productIndex]['isFavorite'] =
            !(_products[productIndex]['isFavorite'] as bool);
      }

      final filteredIndex =
          _filteredProducts.indexWhere((p) => p['id'] == productId);
      if (filteredIndex != -1) {
        _filteredProducts[filteredIndex]['isFavorite'] =
            !(_filteredProducts[filteredIndex]['isFavorite'] as bool);
      }
    });

    HapticFeedback.lightImpact();
  }

  void _shareProduct(Map<String, dynamic> product) {
    // Implement share functionality
    HapticFeedback.selectionClick();
  }

  void _setPriceAlert(Map<String, dynamic> product) {
    // Implement price alert functionality
    HapticFeedback.selectionClick();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Price alert set for ${product['name']}'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showProductContextMenu(Map<String, dynamic> product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.symmetric(vertical: 2.h),
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.outlineDark : AppTheme.outlineLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: (product['isFavorite'] as bool)
                      ? 'favorite'
                      : 'favorite_border',
                  color: (product['isFavorite'] as bool)
                      ? Colors.red
                      : (isDark
                          ? AppTheme.textHighEmphasisDark
                          : AppTheme.textHighEmphasisLight),
                  size: 6.w,
                ),
                title: Text(
                  (product['isFavorite'] as bool)
                      ? 'Remove from Favorites'
                      : 'Add to Favorites',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _toggleFavorite(product['id'] as int);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'share',
                  color: isDark
                      ? AppTheme.textHighEmphasisDark
                      : AppTheme.textHighEmphasisLight,
                  size: 6.w,
                ),
                title: Text(
                  'Share Product',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _shareProduct(product);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'notifications',
                  color: isDark ? AppTheme.warningDark : AppTheme.warningLight,
                  size: 6.w,
                ),
                title: Text(
                  'Set Price Alert',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _setPriceAlert(product);
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      body: Column(
        children: [
          SearchHeaderWidget(
            searchQuery: _searchQuery,
            resultsCount: _filteredProducts.length,
            onBackPressed: () => Navigator.pop(context),
            onFilterPressed: _showFilterBottomSheet,
            onSortPressed: _showSortModal,
            onSearchPressed: () => _showSearchDialog(),
          ),
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Searching best prices...',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: isDark
                                    ? AppTheme.textMediumEmphasisDark
                                    : AppTheme.textMediumEmphasisLight,
                              ),
                        ),
                      ],
                    ),
                  )
                : _filteredProducts.isEmpty
                ? EmptyStateWidget(
                    searchQuery: _searchQuery,
                    onRetrySearch: () {
                      _performSearch(_searchQuery, useCache: false);
                    },
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    itemCount:
                        _filteredProducts.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _filteredProducts.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight,
                              ),
                            ),
                          ),
                        );
                      }

                      final product = _filteredProducts[index];

                      return ProductCardWidget(
                        product: product,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/product-detail-screen',
                            arguments: product,
                          );
                        },
                        onLongPress: () => _showProductContextMenu(product),
                        onFavoriteToggle: () =>
                            _toggleFavorite(product['id'] as int),
                        onShare: () => _shareProduct(product),
                        onPriceAlert: () => _setPriceAlert(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
