import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/product_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Dio _dio = Dio();
  
  // Use localhost for development - Update this for production
  // For Android emulator use: 'http://10.0.2.2:3000'
  // For iOS simulator use: 'http://localhost:3000'
  // For Web (Chrome) use: 'http://localhost:3000'
  // For real device use: 'http://YOUR_COMPUTER_IP:3000'
  final String _baseUrl = 'http://192.168.1.15:3000'; // Changed for real device debugging

  // Initialize the service
  void initialize({String? customBaseUrl}) {
    _dio.options.baseUrl = customBaseUrl ?? _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    
    // Add interceptors for logging and error handling
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print('API: $obj'),
    ));
    
    // Add error interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        print('API Error: ${error.message}');
        print('API Error Response: ${error.response?.data}');
        return handler.next(error);
      },
    ));
  }

  // Check connectivity
  Future<bool> hasInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  // Search products - Now uses Tavily AI-powered search!
  Future<Map<String, dynamic>> searchProducts({
    required String query,
    double? minPrice,
    double? maxPrice,
    List<String>? stores,
    bool useCache = true,
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      print('🔍 Searching for: $query');

      final response = await _dio.get('/api/v1/search', queryParameters: {
        'q': query,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        if (stores != null && stores.isNotEmpty) 'stores': stores.join(','),
        'useCache': useCache.toString(),
      });

      if (response.data['success'] == true) {
        print('✅ Search successful: ${response.data['data']['totalResults']} products found');
        return response.data['data'];
      }

      return {};
    } on DioException catch (e) {
      print('❌ Search error: ${e.message}');
      print('Response: ${e.response?.data}');
      rethrow;
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('Failed to search products: $e');
    }
  }

  // Get product details
  Future<Map<String, dynamic>> getProductDetails({
    required String productId,
    String language = 'fr',
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.get('/api/v1/products/$productId', queryParameters: {
        'lang': language,
      });

      return response.data;
    } catch (e) {
      throw Exception('Failed to get product details: $e');
    }
  }

  // Get trending products
  Future<List<Product>> getTrendingProducts({
    String language = 'fr',
    int limit = 10,
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.get('/api/v1/products/trending', queryParameters: {
        'limit': limit,
      });

      if (response.data['success'] == true && response.data['data'] != null) {
        final List<dynamic> productsData = response.data['data'];
        return productsData.map((json) => Product.fromJson(json)).toList();
      }
      
      return [];
    } on DioException catch (e) {
      print('DioException in getTrendingProducts: ${e.message}');
      if (e.response?.statusCode == 404 || e.response?.statusCode == 500) {
        return []; // Return empty list if endpoint doesn't exist yet
      }
      rethrow;
    } catch (e) {
      print('Error in getTrendingProducts: $e');
      return [];
    }
  }

  // Get price history
  Future<List<Map<String, dynamic>>> getPriceHistory({
    required String productId,
    int months = 6,
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.get('/api/v1/products/$productId/price-history', queryParameters: {
        'months': months,
      });

      return List<Map<String, dynamic>>.from(response.data['history']);
    } catch (e) {
      throw Exception('Failed to get price history: $e');
    }
  }

  // Search by image (AI-powered)
  Future<Map<String, dynamic>> searchByImage({
    required String imageBase64,
    String language = 'fr',
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.post('/api/v1/products/search-by-image', data: {
        'image': imageBase64,
        'lang': language,
      });

      return response.data;
    } catch (e) {
      throw Exception('Failed to search by image: $e');
    }
  }

  // Get store information
  Future<List<Map<String, dynamic>>> getStores() async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.get('/api/v1/stores');
      return List<Map<String, dynamic>>.from(response.data['stores']);
    } catch (e) {
      throw Exception('Failed to get stores: $e');
    }
  }

  // Get categories
  Future<List<Map<String, dynamic>>> getCategories({
    String language = 'fr',
  }) async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await _dio.get('/api/v1/categories', queryParameters: {
        'lang': language,
      });

      return List<Map<String, dynamic>>.from(response.data['categories']);
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }
}
