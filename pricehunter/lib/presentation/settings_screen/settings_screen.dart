import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/about_section_widget.dart';
import './widgets/currency_section_widget.dart';
import './widgets/language_section_widget.dart';
import './widgets/notification_section_widget.dart';
import './widgets/privacy_section_widget.dart';
import './widgets/profile_header_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentLanguage = 'en';
  String _currentCurrency = 'USD';
  Map<String, bool> _notificationSettings = {
    'price_alerts': true,
    'new_features': false,
    'weekly_deals': true,
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _currentLanguage = prefs.getString('language') ?? 'en';
        _currentCurrency = prefs.getString('currency') ?? 'USD';
        _notificationSettings = {
          'price_alerts': prefs.getBool('price_alerts') ?? true,
          'new_features': prefs.getBool('new_features') ?? false,
          'weekly_deals': prefs.getBool('weekly_deals') ?? true,
        };
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveLanguage(String language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', language);
      setState(() {
        _currentLanguage = language;
      });

      // Show feedback to user
      Fluttertoast.showToast(
        msg: language == 'ar'
            ? 'Language changed to Arabic'
            : 'Language changed to French',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } catch (e) {
      _showErrorMessage('Failed to save language preference');
    }
  }

  Future<void> _saveCurrency(String currency) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('currency', currency);
      setState(() {
        _currentCurrency = currency;
      });

      Fluttertoast.showToast(
        msg: 'Currency changed to $currency',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } catch (e) {
      _showErrorMessage('Failed to save currency preference');
    }
  }

  Future<void> _saveNotificationSetting(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
      setState(() {
        _notificationSettings[key] = value;
      });
    } catch (e) {
      _showErrorMessage('Failed to save notification setting');
    }
  }

  Future<void> _clearSearchHistory() async {
    final confirmed = await _showConfirmationDialog(
      'Clear Search History',
      'Are you sure you want to clear all search history? This action cannot be undone.',
    );

    if (confirmed) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('search_history');
        await prefs.remove('recent_searches');

        Fluttertoast.showToast(
          msg: 'Search history cleared successfully',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } catch (e) {
        _showErrorMessage('Failed to clear search history');
      }
    }
  }

  Future<void> _resetPreferences() async {
    final confirmed = await _showConfirmationDialog(
      'Reset Preferences',
      'This will reset all settings to default values. Are you sure you want to continue?',
    );

    if (confirmed) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        setState(() {
          _currentLanguage = 'en';
          _currentCurrency = 'USD';
          _notificationSettings = {
            'price_alerts': true,
            'new_features': false,
            'weekly_deals': true,
          };
        });

        Fluttertoast.showToast(
          msg: 'All preferences reset to default',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } catch (e) {
        _showErrorMessage('Failed to reset preferences');
      }
    }
  }

  void _showDataUsage() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildDataUsageBottomSheet(),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Text(
            'PriceHunter Privacy Policy\n\n'
            'We collect minimal data to provide you with the best price comparison experience:\n\n'
            '• Search queries to improve our service\n'
            '• Device information for app optimization\n'
            '• Usage analytics to enhance features\n\n'
            'We do not sell your personal information to third parties.\n\n'
            'For complete privacy policy, visit our website.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactUs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact Us'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get in touch with our support team:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 2.h),
            _buildContactItem('Email', 'support@pricehunter.com'),
            SizedBox(height: 1.h),
            _buildContactItem('Phone', '+1 (555) 123-4567'),
            SizedBox(height: 1.h),
            _buildContactItem('Website', 'www.pricehunter.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20.w,
          child: Text(
            '$label:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  void _rateApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rate PriceHunter'),
        content: Text(
          'Enjoying PriceHunter? Please take a moment to rate us on the app store. Your feedback helps us improve!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Fluttertoast.showToast(
                msg: 'Thank you for your feedback!',
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildDataUsageBottomSheet() {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 1.h),
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Text(
              'Data Usage & Privacy',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDataUsageItem(
                    'Search Data',
                    'Your search queries are stored locally and used to improve recommendations',
                    'search',
                  ),
                  SizedBox(height: 2.h),
                  _buildDataUsageItem(
                    'Price Tracking',
                    'We monitor prices from partner stores to provide real-time updates',
                    'trending_up',
                  ),
                  SizedBox(height: 2.h),
                  _buildDataUsageItem(
                    'Analytics',
                    'Anonymous usage data helps us improve app performance and features',
                    'analytics',
                  ),
                  SizedBox(height: 2.h),
                  _buildDataUsageItem(
                    'Cache Storage',
                    'Product images and data are cached locally for faster loading',
                    'storage',
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataUsageItem(
      String title, String description, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: AppTheme.lightTheme.primaryColor,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showConfirmationDialog(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Theme.of(context).colorScheme.error,
      textColor: Theme.of(context).colorScheme.onError,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settings'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).colorScheme.onSurface,
            size: 24,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 1.h),

              // Profile Header
              const ProfileHeaderWidget(),

              SizedBox(height: 2.h),

              // Language & Region Section
              LanguageSectionWidget(
                currentLanguage: _currentLanguage,
                onLanguageChanged: _saveLanguage,
              ),

              // Currency Section
              CurrencySectionWidget(
                currentCurrency: _currentCurrency,
                onCurrencyChanged: _saveCurrency,
              ),

              // Notifications Section
              NotificationSectionWidget(
                notificationSettings: _notificationSettings,
                onNotificationChanged: _saveNotificationSetting,
              ),

              // Privacy Section
              PrivacySectionWidget(
                onClearSearchHistory: _clearSearchHistory,
                onResetPreferences: _resetPreferences,
                onDataUsage: _showDataUsage,
              ),

              // About Section
              AboutSectionWidget(
                onPrivacyPolicy: _showPrivacyPolicy,
                onContactUs: _showContactUs,
                onRateApp: _rateApp,
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }
}
