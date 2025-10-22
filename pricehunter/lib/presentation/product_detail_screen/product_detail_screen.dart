import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/api_service.dart';
import './widgets/price_comparison_widget.dart';
import './widgets/price_history_chart_widget.dart';
import './widgets/product_image_gallery_widget.dart';
import './widgets/product_info_widget.dart';
import './widgets/specifications_widget.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? product;
  
  const ProductDetailScreen({super.key, this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final ApiService _apiService = ApiService();
  
  bool _showAppBarTitle = false;
  bool _isFavorite = false;
  bool _isLoading = true;
  
  late Map<String, dynamic> productData;
  late List<Map<String, dynamic>> storeData;
  late List<Map<String, dynamic>> priceHistory;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadProductData();
  }

  Future<void> _loadProductData() async {
    setState(() => _isLoading = true);
    
    try {
      await _initializeProductData();
    } catch (e) {
      print('❌ Error loading product data: $e');
      // Show error - no fallback to mock data
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _showErrorDialog('Failed to load product data: ${e.toString()}');
      return;
    }
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to previous screen
            },
            child: Text('Go Back'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadProductData(); // Retry
            },
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  Future<void> _initializeProductData() async {
    if (widget.product == null) {
      throw Exception('No product data provided');
    }

    print('📦 Product Detail: Processing product data');
    print('   Name: ${widget.product!['name']}');
    
    // Transform the product data
    productData = _transformProductData(widget.product!);
    storeData = _transformStoreData(widget.product!);
    priceHistory = _transformPriceHistory(widget.product!);
    
    // Try to fetch additional details from API if we have an ID
    final productId = widget.product!['id']?.toString();
    if (productId != null && productId.isNotEmpty && !productId.startsWith('trending')) {
      try {
        print('🔄 Fetching additional product details from API...');
        final detailsResponse = await _apiService.getProductDetails(productId: productId);
        
        if (detailsResponse['success'] == true && detailsResponse['data'] != null) {
          print('✅ Additional details fetched successfully');
          // Merge with existing data
          _mergeProductDetails(detailsResponse['data']);
        }
      } catch (e) {
        print('⚠️ Could not fetch additional details: $e');
        // Continue with existing data
      }
    }
  }

  void _mergeProductDetails(Map<String, dynamic> details) {
    // Merge additional details from API with existing data
    if (details['description'] != null && details['description'].toString().isNotEmpty) {
      productData['description'] = details['description'];
    }
    
    if (details['specifications'] != null) {
      productData['specifications'] = details['specifications'];
    }
    
    if (details['storePrices'] != null || details['store_prices'] != null) {
      final apiStores = details['storePrices'] ?? details['store_prices'];
      if (apiStores is List && apiStores.isNotEmpty) {
        storeData = _transformStoreDataFromAPI(apiStores);
      }
    }
    
    if (details['priceHistory'] != null || details['price_history'] != null) {
      final apiHistory = details['priceHistory'] ?? details['price_history'];
      priceHistory = _transformPriceHistoryFromAPI(apiHistory);
    }
  }

  // Transform product data from various sources to detail format
  Map<String, dynamic> _transformProductData(Map<String, dynamic> product) {
    // Handle images from different field names
    List<String> images = [];
    if (product['images'] is List) {
      images = (product['images'] as List).map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    } else if (product['image_url'] != null && product['image_url'].toString().isNotEmpty) {
      images = [product['image_url'].toString()];
    } else if (product['image'] != null && product['image'].toString().isNotEmpty) {
      images = [product['image'].toString()];
    }
    
    // Fallback images if none provided
    if (images.isEmpty) {
      images = ['https://via.placeholder.com/800x800?text=No+Image'];
    }
    
    // Extract description
    String description = product['description']?.toString() ?? '';
    if (description.isEmpty) {
      final stores = _getStoreNames(product);
      description = stores.isNotEmpty 
          ? "Product available at ${stores.join(', ')}. Compare prices across different retailers to find the best deal."
          : "Compare prices across different retailers to find the best deal.";
    }
    
    return {
      "id": product['id']?.toString() ?? "unknown",
      "name": product['name'] ?? "Unknown Product",
      "brand": product['brand'] ?? _extractBrand(product['name'] ?? ""),
      "category": product['category'] ?? "Electronics",
      "description": description,
      "rating": _parseDouble(product['rating'], 4.5),
      "reviewCount": _parseInt(product['review_count'] ?? product['reviewCount'], 0),
      "images": images,
      "priceRange": product['priceRange'] ?? "N/A",
      "inStock": product['inStock'] ?? true,
      "specifications": product['specifications'] ?? {},
    };
  }

  List<String> _getStoreNames(Map<String, dynamic> product) {
    final stores = <String>[];
    
    // From stores field
    if (product['stores'] is List) {
      for (var store in product['stores'] as List) {
        if (store is Map && store['name'] != null) {
          stores.add(store['name'].toString());
        }
      }
    }
    
    // From store_prices field
    if (product['store_prices'] is List) {
      for (var sp in product['store_prices'] as List) {
        if (sp is Map && sp['store_name'] != null) {
          stores.add(sp['store_name'].toString());
        }
      }
    }
    
    return stores.toSet().toList(); // Remove duplicates
  }

  double _parseDouble(dynamic value, double defaultValue) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  // Transform store data from product (old format from search)
  List<Map<String, dynamic>> _transformStoreData(Map<String, dynamic> product) {
    // Try to get from store_prices first (API format)
    if (product['store_prices'] is List) {
      return _transformStoreDataFromAPI(product['store_prices'] as List);
    }
    
    // Fallback to stores field (old search format)
    final stores = product['stores'] as List? ?? [];
    
    if (stores.isEmpty) {
      return _createDefaultStoreData(product);
    }
    
    return stores.map<Map<String, dynamic>>((store) {
      final storeMap = store as Map<String, dynamic>;
      final priceStr = storeMap['price']?.toString() ?? "0";
      final price = _extractPriceFromString(priceStr);
      
      return {
        "storeName": storeMap['name'] ?? "Unknown Store",
        "price": "${price.toStringAsFixed(2)} MAD",
        "originalPrice": null,
        "availability": storeMap['availability'] == 'In Stock' || storeMap['in_stock'] == true,
        "shipping": "Check store for details",
        "purchaseUrl": storeMap['url'] ?? "",
        "rating": 4.5,
        "reviews": 0,
      };
    }).toList();
  }

  // Transform store data from API format (store_prices)
  List<Map<String, dynamic>> _transformStoreDataFromAPI(List storePrices) {
    return storePrices.map<Map<String, dynamic>>((sp) {
      final spMap = sp as Map<String, dynamic>;
      final price = _parseDouble(spMap['price'], 0.0);
      final originalPrice = spMap['original_price'] ?? spMap['originalPrice'];
      
      return {
        "storeName": spMap['store_name'] ?? spMap['storeName'] ?? "Unknown Store",
        "price": "${price.toStringAsFixed(2)} MAD",
        "originalPrice": originalPrice != null ? "${_parseDouble(originalPrice, 0.0).toStringAsFixed(2)} MAD" : null,
        "availability": spMap['in_stock'] ?? spMap['availability'] ?? true,
        "shipping": spMap['shipping_info'] ?? spMap['shippingInfo'] ?? "Standard shipping",
        "purchaseUrl": spMap['url'] ?? spMap['purchase_url'] ?? spMap['purchaseUrl'] ?? "",
        "rating": _parseDouble(spMap['store_rating'] ?? spMap['storeRating'], 4.5),
        "reviews": _parseInt(spMap['store_review_count'] ?? spMap['storeReviewCount'], 0),
      };
    }).toList();
  }

  // Create default store data from product info
  List<Map<String, dynamic>> _createDefaultStoreData(Map<String, dynamic> product) {
    // If we have a price field, create a generic store entry
    if (product['price'] != null) {
      final price = _parseDouble(product['price'], 0.0);
      return [{
        "storeName": product['store'] ?? "Online Store",
        "price": "${price.toStringAsFixed(2)} MAD",
        "originalPrice": product['original_price'] != null 
            ? "${_parseDouble(product['original_price'], 0.0).toStringAsFixed(2)} MAD" 
            : null,
        "availability": product['availability'] ?? true,
        "shipping": "Check store for details",
        "purchaseUrl": product['url'] ?? "",
        "rating": 4.5,
        "reviews": 0,
      }];
    }
    
    return [];
  }

  double _extractPriceFromString(String priceStr) {
    // Remove currency symbols and extra text
    final cleanStr = priceStr.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleanStr) ?? 0.0;
  }

  String _extractBrand(String productName) {
    // Try to extract brand from product name
    final brands = ['Apple', 'Samsung', 'iPhone', 'MacBook', 'iPad', 'Huawei', 'Xiaomi', 'Oppo', 'HP', 'Dell', 'Lenovo'];
    for (var brand in brands) {
      if (productName.toLowerCase().contains(brand.toLowerCase())) {
        return brand;
      }
    }
    return "Brand";
  }

  // Transform price history from product data
  List<Map<String, dynamic>> _transformPriceHistory(Map<String, dynamic> product) {
    // Try to get from price_history field
    final priceHistoryData = product['price_history'] ?? product['priceHistory'];
    
    if (priceHistoryData is Map) {
      final pricePoints = priceHistoryData['pricePoints'] ?? priceHistoryData['price_points'];
      if (pricePoints is List && pricePoints.isNotEmpty) {
        return _transformPriceHistoryFromAPI(Map<String, dynamic>.from(priceHistoryData));
      }
    }
    
    // Generate mock price history based on current prices
    return _generateMockPriceHistory(product);
  }

  // Transform price history from API format
  List<Map<String, dynamic>> _transformPriceHistoryFromAPI(Map<String, dynamic> history) {
    final pricePoints = history['pricePoints'] ?? history['price_points'] ?? [];
    
    if (pricePoints is! List || pricePoints.isEmpty) {
      return []; // Return empty list instead of mock data
    }
    
    return pricePoints.map<Map<String, dynamic>>((point) {
      final pointMap = point as Map<String, dynamic>;
      return {
        "date": pointMap['date'] ?? DateTime.now().toIso8601String(),
        "price": _parseDouble(pointMap['price'], 0.0),
      };
    }).toList();
  }

  // Generate realistic price history based on current price
  List<Map<String, dynamic>> _generateMockPriceHistory(Map<String, dynamic> product) {
    // Return empty list - only show real price history from API
    return [];
  }


  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final showTitle = _scrollController.offset > 200;
    if (showTitle != _showAppBarTitle) {
      setState(() {
        _showAppBarTitle = showTitle;
      });
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    HapticFeedback.lightImpact();

    Fluttertoast.showToast(
      msg: _isFavorite ? "Added to favorites" : "Removed from favorites",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      textColor: AppTheme.lightTheme.colorScheme.onSurface,
    );
  }

  void _shareProduct() {
    HapticFeedback.lightImpact();

    final priceInfo = storeData.isNotEmpty 
        ? '\nBest price: ${storeData.first['price']}\n' 
        : '\n';

    final shareText = '''
Check out this amazing product: ${productData['name']}

${productData['description']}$priceInfo
Compare prices and buy now!
''';

    Share.share(
      shareText,
      subject: 'Great deal on ${productData['name']}',
    );
  }

  void _setPriceAlert() {
    HapticFeedback.mediumImpact();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Set Price Alert',
              style: AppTheme.lightTheme.textTheme.titleLarge,
            ),
            SizedBox(height: 2.h),
            Text(
              'Get notified when the price drops below your target price.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            TextField(
              decoration: InputDecoration(
                labelText: 'Target Price (\$)',
                prefixText: '\$ ',
                hintText: '1000.00',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Fluttertoast.showToast(
                        msg: "Price alert set successfully!",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                      );
                    },
                    child: Text('Set Alert'),
                  ),
                ),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }

  void _compareSimilar() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, AppRoutes.productComparison);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 6.w,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.primaryColor,
              ),
              SizedBox(height: 2.h),
              Text(
                'Loading product details...',
                style: AppTheme.lightTheme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Translucent App Bar
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            pinned: true,
            backgroundColor: _showAppBarTitle
                ? AppTheme.lightTheme.colorScheme.surface
                : Colors.transparent,
            elevation: _showAppBarTitle ? 2 : 0,
            leading: Container(
              margin: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: IconButton(
                icon: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: Colors.white,
                  size: 6.w,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            title: _showAppBarTitle
                ? Text(
                    productData['name'] as String,
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            actions: [
              Container(
                margin: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: _showAppBarTitle
                      ? Colors.transparent
                      : Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: IconButton(
                  icon: CustomIconWidget(
                    iconName: 'more_vert',
                    color: _showAppBarTitle
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : Colors.white,
                    size: 6.w,
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Gallery
                ProductImageGalleryWidget(
                  images: (productData['images'] as List).cast<String>(),
                  productName: productData['name'] as String,
                ),

                // Product Information
                ProductInfoWidget(
                  productName: productData['name'] as String,
                  description: productData['description'] as String,
                  brand: productData['brand'] as String,
                  rating: (productData['rating'] as num).toDouble(),
                  reviewCount: productData['reviewCount'] as int,
                ),

                // Price Comparison (only show if stores available)
                if (storeData.isNotEmpty)
                  PriceComparisonWidget(
                    storeData: storeData,
                  )
                else
                  Container(
                    margin: EdgeInsets.all(4.w),
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(3.w),
                    ),
                    child: Column(
                      children: [
                        CustomIconWidget(
                          iconName: 'store',
                          size: 12.w,
                          color: AppTheme.lightTheme.colorScheme.outline,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'No Store Prices Available',
                          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Price comparison data is not available for this product yet.',
                          style: AppTheme.lightTheme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                // Specifications (only show if available)
                if (productData['specifications'] != null && 
                    (productData['specifications'] as Map<String, dynamic>).isNotEmpty)
                  SpecificationsWidget(
                    specifications:
                        productData['specifications'] as Map<String, dynamic>,
                  ),

                // Price History Chart (only show if available)
                if (priceHistory.isNotEmpty)
                  PriceHistoryChartWidget(
                    priceHistory: priceHistory,
                  )
                else
                  Container(
                    margin: EdgeInsets.all(4.w),
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(3.w),
                    ),
                    child: Column(
                      children: [
                        CustomIconWidget(
                          iconName: 'show_chart',
                          size: 12.w,
                          color: AppTheme.lightTheme.colorScheme.outline,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Price History Not Available',
                          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Price tracking data will be available after this product has been tracked for some time.',
                          style: AppTheme.lightTheme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                // Bottom spacing for floating buttons
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ],
      ),

      // Floating Action Buttons
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Favorite Button
          FloatingActionButton(
            heroTag: "favorite",
            onPressed: _toggleFavorite,
            backgroundColor: _isFavorite
                ? Colors.red
                : AppTheme.lightTheme.colorScheme.surface,
            child: CustomIconWidget(
              iconName: _isFavorite ? 'favorite' : 'favorite_border',
              color: _isFavorite
                  ? Colors.white
                  : AppTheme.lightTheme.colorScheme.onSurface,
              size: 6.w,
            ),
          ),

          SizedBox(height: 2.h),

          // Share Button
          FloatingActionButton(
            heroTag: "share",
            onPressed: _shareProduct,
            backgroundColor: AppTheme.lightTheme.primaryColor,
            child: CustomIconWidget(
              iconName: 'share',
              color: Colors.white,
              size: 6.w,
            ),
          ),
        ],
      ),

      // Bottom Sticky Bar
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _setPriceAlert,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    side: BorderSide(
                      color: AppTheme.lightTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'notifications',
                        color: AppTheme.lightTheme.primaryColor,
                        size: 5.w,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Set Price Alert',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.lightTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: _compareSimilar,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    backgroundColor: AppTheme.lightTheme.primaryColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'compare',
                        color: Colors.white,
                        size: 5.w,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Compare Similar',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
