import 'package:flutter/material.dart';

class AppLocalizations {
  static final AppLocalizations _instance = AppLocalizations._internal();
  factory AppLocalizations() => _instance;
  AppLocalizations._internal();

  // Current language
  String _currentLanguage = 'fr';

  // Language data
  static const Map<String, Map<String, String>> _translations = {
    'fr': {
      // App name
      'app_name': 'PriceHunter',
      'app_tagline': 'Trouvez les meilleurs prix au Maroc',
      
      // Navigation
      'home': 'Accueil',
      'search': 'Recherche',
      'favorites': 'Favoris',
      'history': 'Historique',
      'settings': 'Paramètres',
      
      // Search
      'search_placeholder': 'Rechercher un produit...',
      'search_by_camera': 'Rechercher par photo',
      'search_by_voice': 'Recherche vocale',
      'recent_searches': 'Recherches récentes',
      'trending_products': 'Produits tendance',
      'no_results': 'Aucun résultat trouvé',
      'try_different_keywords': 'Essayez des mots-clés différents',
      
      // Categories
      'smartphones': 'Smartphones',
      'laptops': 'Ordinateurs portables',
      'tablets': 'Tablettes',
      'accessories': 'Accessoires',
      'audio': 'Audio',
      'gaming': 'Gaming',
      
      // Product details
      'price_range': 'Fourchette de prix',
      'original_price': 'Prix original',
      'discount': 'Réduction',
      'in_stock': 'En stock',
      'out_of_stock': 'Rupture de stock',
      'limited_stock': 'Stock limité',
      'free_shipping': 'Livraison gratuite',
      'specifications': 'Spécifications',
      'reviews': 'Avis',
      'add_to_favorites': 'Ajouter aux favoris',
      'remove_from_favorites': 'Retirer des favoris',
      'share_product': 'Partager le produit',
      'compare_prices': 'Comparer les prix',
      
      // Stores
      'jumia': 'Jumia',
      'avito': 'Avito',
      'amazon': 'Amazon',
      'aliexpress': 'AliExpress',
      'technopolis': 'Technopolis',
      'boulanger': 'Boulanger',
      
      // Settings
      'language': 'Langue',
      'currency': 'Devise',
      'notifications': 'Notifications',
      'privacy': 'Confidentialité',
      'about': 'À propos',
      'contact_us': 'Nous contacter',
      'rate_app': 'Évaluer l\'app',
      'privacy_policy': 'Politique de confidentialité',
      'terms_of_service': 'Conditions d\'utilisation',
      
      // Notifications
      'price_alerts': 'Alertes de prix',
      'new_features': 'Nouvelles fonctionnalités',
      'weekly_deals': 'Offres hebdomadaires',
      
      // Errors
      'error_occurred': 'Une erreur s\'est produite',
      'no_internet': 'Pas de connexion internet',
      'try_again': 'Réessayer',
      'camera_permission_required': 'Permission caméra requise',
      
      // Success messages
      'added_to_favorites': 'Ajouté aux favoris',
      'removed_from_favorites': 'Retiré des favoris',
      'search_history_cleared': 'Historique de recherche effacé',
      'preferences_saved': 'Préférences sauvegardées',
      
      // Price comparison
      'best_price': 'Meilleur prix',
      'price_history': 'Historique des prix',
      'price_drop': 'Baisse de prix',
      'price_increase': 'Hausse de prix',
      'price_stable': 'Prix stable',
      
      // Moroccan specific
      'mad_currency': 'Dirham marocain',
      'morocco': 'Maroc',
      'casablanca': 'Casablanca',
      'rabat': 'Rabat',
      'marrakech': 'Marrakech',
      'fes': 'Fès',
      'tangier': 'Tanger',
      'agadir': 'Agadir',
    },
    'ar': {
      // App name
      'app_name': 'صائد الأسعار',
      'app_tagline': 'اعثر على أفضل الأسعار في المغرب',
      
      // Navigation
      'home': 'الرئيسية',
      'search': 'البحث',
      'favorites': 'المفضلة',
      'history': 'السجل',
      'settings': 'الإعدادات',
      
      // Search
      'search_placeholder': 'البحث عن منتج...',
      'search_by_camera': 'البحث بالكاميرا',
      'search_by_voice': 'البحث الصوتي',
      'recent_searches': 'البحوث الأخيرة',
      'trending_products': 'المنتجات الرائجة',
      'no_results': 'لم يتم العثور على نتائج',
      'try_different_keywords': 'جرب كلمات مفتاحية مختلفة',
      
      // Categories
      'smartphones': 'الهواتف الذكية',
      'laptops': 'أجهزة الكمبيوتر المحمولة',
      'tablets': 'الأجهزة اللوحية',
      'accessories': 'الملحقات',
      'audio': 'الصوتيات',
      'gaming': 'الألعاب',
      
      // Product details
      'price_range': 'نطاق السعر',
      'original_price': 'السعر الأصلي',
      'discount': 'الخصم',
      'in_stock': 'متوفر',
      'out_of_stock': 'نفذ من المخزون',
      'limited_stock': 'مخزون محدود',
      'free_shipping': 'شحن مجاني',
      'specifications': 'المواصفات',
      'reviews': 'التقييمات',
      'add_to_favorites': 'إضافة إلى المفضلة',
      'remove_from_favorites': 'إزالة من المفضلة',
      'share_product': 'مشاركة المنتج',
      'compare_prices': 'مقارنة الأسعار',
      
      // Stores
      'jumia': 'جوميا',
      'avito': 'أفيتو',
      'amazon': 'أمازون',
      'aliexpress': 'علي إكسبريس',
      'technopolis': 'تكنوبوليس',
      'boulanger': 'بولانجيه',
      
      // Settings
      'language': 'اللغة',
      'currency': 'العملة',
      'notifications': 'الإشعارات',
      'privacy': 'الخصوصية',
      'about': 'حول',
      'contact_us': 'اتصل بنا',
      'rate_app': 'قيّم التطبيق',
      'privacy_policy': 'سياسة الخصوصية',
      'terms_of_service': 'شروط الخدمة',
      
      // Notifications
      'price_alerts': 'تنبيهات الأسعار',
      'new_features': 'الميزات الجديدة',
      'weekly_deals': 'العروض الأسبوعية',
      
      // Errors
      'error_occurred': 'حدث خطأ',
      'no_internet': 'لا يوجد اتصال بالإنترنت',
      'try_again': 'حاول مرة أخرى',
      'camera_permission_required': 'مطلوب إذن الكاميرا',
      
      // Success messages
      'added_to_favorites': 'تمت الإضافة إلى المفضلة',
      'removed_from_favorites': 'تمت الإزالة من المفضلة',
      'search_history_cleared': 'تم مسح سجل البحث',
      'preferences_saved': 'تم حفظ التفضيلات',
      
      // Price comparison
      'best_price': 'أفضل سعر',
      'price_history': 'تاريخ الأسعار',
      'price_drop': 'انخفاض السعر',
      'price_increase': 'ارتفاع السعر',
      'price_stable': 'السعر مستقر',
      
      // Moroccan specific
      'mad_currency': 'الدرهم المغربي',
      'morocco': 'المغرب',
      'casablanca': 'الدار البيضاء',
      'rabat': 'الرباط',
      'marrakech': 'مراكش',
      'fes': 'فاس',
      'tangier': 'طنجة',
      'agadir': 'أكادير',
    },
  };

  // Set current language
  void setLanguage(String language) {
    if (_translations.containsKey(language)) {
      _currentLanguage = language;
    }
  }

  // Get current language
  String get currentLanguage => _currentLanguage;

  // Get translation
  String get(String key) {
    return _translations[_currentLanguage]?[key] ?? 
           _translations['fr']?[key] ?? 
           key;
  }

  // Get translation with parameters
  String getWithParams(String key, Map<String, String> params) {
    String translation = get(key);
    params.forEach((param, value) {
      translation = translation.replaceAll('{$param}', value);
    });
    return translation;
  }

  // Check if current language is RTL
  bool get isRTL => _currentLanguage == 'ar';

  // Get text direction
  TextDirection get textDirection => isRTL ? TextDirection.rtl : TextDirection.ltr;

  // Get supported languages
  static List<String> get supportedLanguages => _translations.keys.toList();

  // Get language display name
  static String getLanguageDisplayName(String languageCode) {
    switch (languageCode) {
      case 'fr':
        return 'Français';
      case 'ar':
        return 'العربية';
      default:
        return languageCode.toUpperCase();
    }
  }

  // Get language flag emoji
  static String getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'fr':
        return '🇫🇷';
      case 'ar':
        return '🇸🇦';
      default:
        return '🌐';
    }
  }
}
