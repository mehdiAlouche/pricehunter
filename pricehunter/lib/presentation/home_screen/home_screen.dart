import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/api_service.dart';
import '../../core/models/product_model.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/language_toggle_widget.dart';
import './widgets/recent_searches_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/trending_products_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _currentLanguage = 'FR';
  int _currentTabIndex = 0;
  List<String> _recentSearches = [];
  bool _isLoading = false;
  List<Product> _trendingProducts = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
    _loadTrendingProducts();
  }

  Future<void> _loadUserPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _currentLanguage = prefs.getString('language') ?? 'FR';
        _recentSearches = prefs.getStringList('recent_searches') ?? [];
      });
    } catch (e) {
      // Silent fail - use defaults
    }
  }

  Future<void> _saveUserPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', _currentLanguage);
      await prefs.setStringList('recent_searches', _recentSearches);
    } catch (e) {
      // Silent fail
    }
  }

  void _onLanguageChanged(String language) {
    setState(() {
      _currentLanguage = language;
    });
    _saveUserPreferences();
  }

  void _onSearchSubmitted(String query) {
    if (query.trim().isEmpty) return;

    setState(() {
      _recentSearches.removeWhere((search) => search == query);
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.take(10).toList();
      }
    });
    _saveUserPreferences();

    // Navigate to search results with the query
    Navigator.pushNamed(
      context,
      '/search-results-screen',
      arguments: query,
    );
  }

  void _onSearchDelete(String query) {
    setState(() {
      _recentSearches.remove(query);
    });
    _saveUserPreferences();
  }

  void _onCameraPressed() {
    Navigator.pushNamed(context, '/camera-search-screen');
  }

  void _onVoicePressed() {
    // Voice search feedback handled in SearchBarWidget
  }

  void _onProductTap(Product product) {
    // Convert Product model to Map for navigation
    final productData = product.toJson();
    
    // Navigate to product detail screen with product data
    Navigator.pushNamed(
      context, 
      '/product-detail-screen',
      arguments: productData,
    );
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentTabIndex = index;
    });

    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        // Navigate to favorites (not implemented)
        break;
      case 2:
        // Navigate to history (not implemented)
        break;
      case 3:
        Navigator.pushNamed(context, '/settings-screen');
        break;
    }
  }

  Future<void> _loadTrendingProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final products = await ApiService().getTrendingProducts(
        language: _currentLanguage.toLowerCase(),
        limit: 10,
      );
      
      setState(() {
        _trendingProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading trending products: $e');
      setState(() {
        _errorMessage = 'Failed to load products';
        _isLoading = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadTrendingProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with language toggle
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _currentLanguage == 'AR' ? 'صائد الأسعار' : 'PriceHunter',
                      style:
                          AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                      textAlign: _currentLanguage == 'AR'
                          ? TextAlign.right
                          : TextAlign.left,
                    ),
                  ),
                  // LanguageToggleWidget(
                  //   currentLanguage: _currentLanguage,
                  //   onLanguageChanged: _onLanguageChanged,
                  // ),
                ],
              ),
            ),

            // Search bar
            SearchBarWidget(
              currentLanguage: _currentLanguage,
              onSearchSubmitted: _onSearchSubmitted,
              onCameraPressed: _onCameraPressed,
              onVoicePressed: _onVoicePressed,
            ),

            // Main content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppTheme.lightTheme.colorScheme.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),

                      // Recent searches
                      RecentSearchesWidget(
                        recentSearches: _recentSearches,
                        currentLanguage: _currentLanguage,
                        onSearchTap: _onSearchSubmitted,
                        onSearchDelete: _onSearchDelete,
                      ),

                      SizedBox(height: 3.h),

                      // Trending products
                      TrendingProductsWidget(
                        trendingProducts: _trendingProducts,
                        currentLanguage: _currentLanguage,
                        onProductTap: _onProductTap,
                      ),

                      SizedBox(height: 10.h), // Bottom padding for FAB
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentTabIndex,
        currentLanguage: _currentLanguage,
        onTabChanged: _onTabChanged,
      ),

      // Floating action button for quick camera access
      floatingActionButton: FloatingActionButton(
        onPressed: _onCameraPressed,
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        child: CustomIconWidget(
          iconName: 'qr_code_scanner',
          color: Colors.white,
          size: 28,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
