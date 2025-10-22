# 📱 PriceHunter Mobile App - Flutter Frontend

> **Modern Flutter mobile application for AI-powered price comparison**

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Material Design](https://img.shields.io/badge/Material%20Design-757575?style=for-the-badge&logo=material-design&logoColor=white)](https://material.io)

## 🌟 Overview

PriceHunter mobile app is a Flutter-based cross-platform application that provides users with AI-powered price comparison capabilities. The app connects to the PriceHunter backend API to search for products across multiple Moroccan retailers and display the best deals.

## ✨ Features

- 🔍 **AI-Powered Search** - Search products using natural language
- 📊 **Price Comparison** - Compare prices across multiple stores
- 📈 **Price History** - Track price changes over time
- ❤️ **Favorites** - Save products for later viewing
- 🔔 **Price Alerts** - Get notified when prices drop
- 📷 **Camera Search** - Search products by taking photos
- 🌐 **Multi-language** - French and Arabic support
- 🎨 **Modern UI** - Beautiful, responsive Material Design
- 📱 **Cross-Platform** - Works on iOS and Android
- ⚡ **Fast Performance** - Optimized for smooth user experience

## 🏗️ Architecture

```
lib/
├── core/                    # Core functionality
│   ├── app_export.dart     # Global exports
│   ├── models/             # Data models
│   │   └── product_model.dart
│   └── services/           # API services
│       └── api_service.dart
├── presentation/           # UI screens and widgets
│   ├── home_screen/        # Main home screen
│   ├── search_results_screen/  # Search results
│   ├── product_detail_screen/  # Product details
│   ├── camera_search_screen/   # Camera search
│   ├── settings_screen/    # App settings
│   └── splash_screen/      # App splash screen
├── routes/                 # Navigation
│   └── app_routes.dart
├── theme/                  # App theming
│   └── app_theme.dart
├── widgets/                # Reusable components
│   ├── custom_image_widget.dart
│   ├── custom_icon_widget.dart
│   └── custom_error_widget.dart
└── main.dart              # App entry point
```

## 🚀 Quick Start

### Prerequisites

- **Flutter SDK** (^3.29.2)
- **Dart SDK** (^3.0.0)
- **Android Studio** / **VS Code** with Flutter extensions
- **Android SDK** / **Xcode** (for iOS development)

### Installation

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure API Endpoint**
   
   Update `lib/core/services/api_service.dart`:
   ```dart
   // For development (emulator)
   final String _baseUrl = 'http://10.0.2.2:3000';
   
   // For real device (replace with your computer's IP)
   final String _baseUrl = 'http://192.168.1.15:3000';
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

## 📱 Screens Overview

### 🏠 Home Screen
- **Search Bar** - AI-powered product search
- **Trending Products** - Popular products from search history
- **Quick Actions** - Camera search, voice search
- **Language Toggle** - French/Arabic support

### 🔍 Search Results Screen
- **Product List** - Search results with prices
- **Filter Options** - Price range, stores, categories
- **Sort Options** - Price, rating, popularity
- **Best Deal Highlight** - Shows savings

### 📦 Product Detail Screen
- **Product Images** - Image gallery
- **Product Info** - Name, brand, description
- **Price Comparison** - All available stores
- **Price History** - Price trend chart
- **Specifications** - Technical details
- **Actions** - Add to favorites, share, set alerts

### 📷 Camera Search Screen
- **Camera Interface** - Take product photos
- **Image Processing** - AI-powered product recognition
- **Search Results** - Find similar products

### ⚙️ Settings Screen
- **Language Selection** - French/Arabic
- **Notifications** - Price alert settings
- **Account** - User profile management
- **About** - App information

## 🎨 UI Components

### Custom Widgets

#### CustomImageWidget
```dart
CustomImageWidget(
  imageUrl: 'https://example.com/image.jpg',
  width: 100,
  height: 100,
  fit: BoxFit.cover,
)
```

#### CustomIconWidget
```dart
CustomIconWidget(
  iconName: 'search',
  color: Colors.blue,
  size: 24,
)
```

#### CustomErrorWidget
```dart
CustomErrorWidget(
  errorDetails: errorDetails,
)
```

### Responsive Design

The app uses the **Sizer** package for responsive design:

```dart
Container(
  width: 50.w,    // 50% of screen width
  height: 20.h,   // 20% of screen height
  margin: EdgeInsets.all(4.w),  // 4% margin
  child: Text(
    'Responsive Text',
    style: TextStyle(fontSize: 16.sp),  // 16sp font size
  ),
)
```

## 🌐 API Integration

### ApiService Usage

```dart
final apiService = ApiService();

// Search products
final results = await apiService.searchProducts(
  query: 'iPhone 15',
  minPrice: 5000,
  maxPrice: 20000,
);

// Get trending products
final trending = await apiService.getTrendingProducts();

// Get product details
final details = await apiService.getProductDetails(
  productId: 'product-123',
);

// Search by image
final imageResults = await apiService.searchByImage(
  imageBase64: base64Image,
);
```

### Error Handling

```dart
try {
  final results = await apiService.searchProducts(query: 'iPhone');
  // Handle success
} catch (e) {
  // Handle error
  print('Search failed: $e');
}
```

## 🎨 Theming

### Light Theme
- **Primary**: Blue (#2196F3)
- **Secondary**: Light Blue (#E3F2FD)
- **Surface**: White (#FFFFFF)
- **Background**: Light Gray (#F5F5F5)

### Dark Theme
- **Primary**: Blue (#2196F3)
- **Secondary**: Dark Blue (#1976D2)
- **Surface**: Dark Gray (#121212)
- **Background**: Black (#000000)

### Custom Theme Usage

```dart
// Access theme
final theme = Theme.of(context);

// Use theme colors
Container(
  color: theme.colorScheme.primary,
  child: Text(
    'Themed Text',
    style: theme.textTheme.headlineMedium,
  ),
)
```

## 📱 Platform-Specific Features

### Android
- **Material Design** components
- **Back button** handling
- **Status bar** customization
- **Permissions** for camera and storage

### iOS
- **Cupertino** design elements
- **Safe area** handling
- **Navigation** gestures
- **iOS-specific** permissions

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter test integration_test/
```

## 📦 Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS App
```bash
flutter build ios --release
```

### Web App
```bash
flutter build web --release
```

## 🔧 Configuration

### Environment Configuration

Create `env.json` for environment-specific settings:

```json
{
  "API_BASE_URL": "https://api.pricehunter.ma",
  "SUPABASE_URL": "https://your-project.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key"
}
```

### Build Configuration

#### Android (`android/app/build.gradle`)
```gradle
android {
    compileSdk 36
    defaultConfig {
        minSdkVersion 23
        targetSdkVersion 36
    }
}
```

#### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to search products by photo</string>
```

## 📊 Performance Optimization

### Image Optimization
- **Cached Network Images** - Automatic caching
- **Image Compression** - Optimized file sizes
- **Lazy Loading** - Load images as needed

### State Management
- **setState** for simple state
- **FutureBuilder** for async data
- **StreamBuilder** for real-time data

### Memory Management
- **Dispose** controllers properly
- **Remove** listeners in dispose()
- **Clear** caches when needed

## 🐛 Debugging

### Debug Mode
```bash
flutter run --debug
```

### Release Mode
```bash
flutter run --release
```

### Profile Mode
```bash
flutter run --profile
```

### Debug Tools
- **Flutter Inspector** - Widget tree inspection
- **Performance View** - Frame rendering analysis
- **Network Inspector** - API call monitoring

## 📱 Device Testing

### Android Devices
- **Physical Devices** - Test on real Android phones
- **Emulators** - Android Studio emulators
- **Different Screen Sizes** - Various device sizes

### iOS Devices
- **Physical Devices** - Test on real iPhones/iPads
- **Simulators** - Xcode simulators
- **Different iOS Versions** - Test compatibility

## 🚀 Deployment

### Google Play Store
1. Build release APK/AAB
2. Create Play Console account
3. Upload app bundle
4. Configure store listing
5. Submit for review

### Apple App Store
1. Build iOS app
2. Create App Store Connect account
3. Upload app via Xcode
4. Configure app information
5. Submit for review

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Add** tests if applicable
5. **Submit** a pull request

## 📞 Support

- **Documentation**: This README file
- **Issues**: Create GitHub issues for bugs
- **Questions**: Check troubleshooting guide

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ using Flutter** 🚀

*Providing users with the best price comparison experience on mobile*