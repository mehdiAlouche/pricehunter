import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/comparison_card_widget.dart';
import './widgets/comparison_toolbar_widget.dart';
import './widgets/spec_comparison_widget.dart';

class ProductComparisonScreen extends StatefulWidget {
  const ProductComparisonScreen({super.key});

  @override
  State<ProductComparisonScreen> createState() =>
      _ProductComparisonScreenState();
}

class _ProductComparisonScreenState extends State<ProductComparisonScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _showSpecComparison = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Mock comparison data - in real app this would come from state management
  final List<Map<String, dynamic>> _comparedProducts = [
    {
      "id": "prod_001",
      "name": "Samsung Galaxy S24 Ultra 256GB",
      "brand": "Samsung",
      "image":
          "https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?w=800&h=800&fit=crop",
      "rating": 4.7,
      "reviewCount": 2847,
      "specifications": {
        "display": {
          "screen_size": "6.8 inches",
          "resolution": "3120 x 1440 pixels",
          "display_type": "Dynamic AMOLED 2X",
          "refresh_rate": "120Hz adaptive",
          "brightness": "2600 nits peak"
        },
        "performance": {
          "processor": "Snapdragon 8 Gen 3",
          "ram": "12GB LPDDR5X",
          "storage": "256GB UFS 4.0",
          "operating_system": "Android 14"
        },
        "camera": {
          "main_camera": "200MP f/1.7 OIS",
          "ultra_wide": "12MP f/2.2",
          "telephoto": "50MP f/3.4 5x optical zoom",
          "front_camera": "12MP f/2.2"
        },
        "battery": {
          "capacity": "5000mAh",
          "fast_charging": "45W wired",
          "wireless_charging": "15W Qi wireless"
        }
      },
      "stores": [
        {
          "storeName": "Jumia",
          "price": "\$1,199.99",
          "originalPrice": "\$1,399.99",
          "availability": true,
          "purchaseUrl": "https://jumia.com/samsung-galaxy-s24-ultra"
        },
        {
          "storeName": "Avito",
          "price": "\$1,249.99",
          "availability": true,
          "purchaseUrl": "https://avito.com/samsung-galaxy-s24-ultra"
        }
      ]
    },
    {
      "id": "prod_002",
      "name": "iPhone 15 Pro Max 256GB",
      "brand": "Apple",
      "image":
          "https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800&h=800&fit=crop",
      "rating": 4.8,
      "reviewCount": 3421,
      "specifications": {
        "display": {
          "screen_size": "6.7 inches",
          "resolution": "2796 x 1290 pixels",
          "display_type": "Super Retina XDR OLED",
          "refresh_rate": "120Hz ProMotion",
          "brightness": "2000 nits peak"
        },
        "performance": {
          "processor": "A17 Pro",
          "ram": "8GB",
          "storage": "256GB",
          "operating_system": "iOS 17"
        },
        "camera": {
          "main_camera": "48MP f/1.78 OIS",
          "ultra_wide": "12MP f/2.2",
          "telephoto": "12MP f/2.8 3x optical zoom",
          "front_camera": "12MP f/1.9"
        },
        "battery": {
          "capacity": "4441mAh",
          "fast_charging": "27W wired",
          "wireless_charging": "15W MagSafe"
        }
      },
      "stores": [
        {
          "storeName": "Jumia",
          "price": "\$1,399.99",
          "availability": true,
          "purchaseUrl": "https://jumia.com/iphone-15-pro-max"
        },
        {
          "storeName": "TechStore",
          "price": "\$1,349.99",
          "originalPrice": "\$1,499.99",
          "availability": true,
          "purchaseUrl": "https://techstore.com/iphone-15-pro-max"
        }
      ]
    },
    {
      "id": "prod_003",
      "name": "Google Pixel 8 Pro 256GB",
      "brand": "Google",
      "image":
          "https://images.unsplash.com/photo-1580910051074-3eb694886505?w=800&h=800&fit=crop",
      "rating": 4.6,
      "reviewCount": 1892,
      "specifications": {
        "display": {
          "screen_size": "6.7 inches",
          "resolution": "2992 x 1344 pixels",
          "display_type": "LTPO OLED",
          "refresh_rate": "120Hz adaptive",
          "brightness": "2400 nits peak"
        },
        "performance": {
          "processor": "Google Tensor G3",
          "ram": "12GB LPDDR5X",
          "storage": "256GB UFS 3.1",
          "operating_system": "Android 14"
        },
        "camera": {
          "main_camera": "50MP f/1.68 OIS",
          "ultra_wide": "48MP f/1.95",
          "telephoto": "48MP f/2.8 5x optical zoom",
          "front_camera": "10.5MP f/2.2"
        },
        "battery": {
          "capacity": "5050mAh",
          "fast_charging": "30W wired",
          "wireless_charging": "23W Qi wireless"
        }
      },
      "stores": [
        {
          "storeName": "Avito",
          "price": "\$999.99",
          "originalPrice": "\$1,199.99",
          "availability": true,
          "purchaseUrl": "https://avito.com/google-pixel-8-pro"
        },
        {
          "storeName": "TechStore",
          "price": "\$1,049.99",
          "availability": false,
          "purchaseUrl": "https://techstore.com/google-pixel-8-pro"
        }
      ]
    }
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    HapticFeedback.selectionClick();
  }

  void _addProduct() {
    HapticFeedback.lightImpact();
    if (_comparedProducts.length >= 4) {
      Fluttertoast.showToast(
        msg: "Maximum 4 products can be compared",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.searchResults);
  }

  void _removeCurrentProduct() {
    if (_comparedProducts.length <= 2) {
      Fluttertoast.showToast(
        msg: "Minimum 2 products required for comparison",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Product'),
        content: Text(
            'Are you sure you want to remove "${_comparedProducts[_currentIndex]['name']}" from comparison?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _comparedProducts.removeAt(_currentIndex);
                if (_currentIndex >= _comparedProducts.length) {
                  _currentIndex = _comparedProducts.length - 1;
                }
              });
              Navigator.pop(context);
              _pageController.animateToPage(
                _currentIndex,
                duration: Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _shareComparison() {
    HapticFeedback.lightImpact();

    final productNames = _comparedProducts
        .map((product) => product['name'] as String)
        .join(' vs ');

    final shareText = '''
Product Comparison: $productNames

Compare specifications and prices across multiple stores.

Check it out on our app!
''';

    Share.share(
      shareText,
      subject: 'Product Comparison - $productNames',
    );
  }

  void _clearAll() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Comparison'),
        content: Text(
            'Are you sure you want to remove all products from comparison?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _toggleSpecComparison() {
    setState(() {
      _showSpecComparison = !_showSpecComparison;
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Compare Products (${_comparedProducts.length})',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            size: 6.w,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'clear_all',
              size: 6.w,
            ),
            onPressed: _clearAll,
            tooltip: 'Clear All',
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: _showSpecComparison ? 'view_carousel' : 'table_chart',
              size: 6.w,
            ),
            onPressed: _toggleSpecComparison,
            tooltip: _showSpecComparison ? 'Card View' : 'Spec View',
          ),
        ],
        elevation: 2,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _showSpecComparison
            ? SpecComparisonWidget(
                products: _comparedProducts,
              )
            : Column(
                children: [
                  // Page Indicator
                  if (_comparedProducts.length > 1)
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _comparedProducts.length,
                          (index) => Container(
                            margin: EdgeInsets.symmetric(horizontal: 1.w),
                            width: _currentIndex == index ? 8.w : 2.w,
                            height: 1.h,
                            decoration: BoxDecoration(
                              color: _currentIndex == index
                                  ? AppTheme.lightTheme.primaryColor
                                  : AppTheme.lightTheme.colorScheme.outline,
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Product Cards
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      itemCount: _comparedProducts.length,
                      itemBuilder: (context, index) {
                        return ComparisonCardWidget(
                          product: _comparedProducts[index],
                          isActive: index == _currentIndex,
                          onProductTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.productDetail,
                              arguments: _comparedProducts[index]['id'],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: ComparisonToolbarWidget(
        onAddProduct: _addProduct,
        onRemoveProduct: _removeCurrentProduct,
        onShareComparison: _shareComparison,
        canRemove: _comparedProducts.length > 2,
        canAdd: _comparedProducts.length < 4,
      ),
    );
  }
}
