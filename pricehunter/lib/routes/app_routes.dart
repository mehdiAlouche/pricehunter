import 'package:flutter/material.dart';
import '../presentation/search_results_screen/search_results_screen.dart';
import '../presentation/product_detail_screen/product_detail_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/settings_screen/settings_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/camera_search_screen/camera_search_screen.dart';
import '../presentation/product_comparison_screen/product_comparison_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String searchResults = '/search-results-screen';
  static const String productDetail = '/product-detail-screen';
  static const String splash = '/splash-screen';
  static const String settings = '/settings-screen';
  static const String home = '/home-screen';
  static const String cameraSearch = '/camera-search-screen';
  static const String productComparison = '/product-comparison-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    settings: (context) => const SettingsScreen(),
    home: (context) => const HomeScreen(),
    cameraSearch: (context) => const CameraSearchScreen(),
    productComparison: (context) => const ProductComparisonScreen(),
    // searchResults and productDetail are handled in onGenerateRoute
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case searchResults:
        final String? query = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (context) => SearchResultsScreen(initialQuery: query),
        );
      
      case productDetail:
        final Map<String, dynamic>? product = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product),
        );
      
      default:
        return null;
    }
  }
}
