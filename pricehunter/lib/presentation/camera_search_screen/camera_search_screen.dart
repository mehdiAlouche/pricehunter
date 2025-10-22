import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';
import 'dart:convert';

import '../../core/app_export.dart';
import '../../core/services/api_service.dart';

class CameraSearchScreen extends StatefulWidget {
  const CameraSearchScreen({super.key});

  @override
  State<CameraSearchScreen> createState() => _CameraSearchScreenState();
}

class _CameraSearchScreenState extends State<CameraSearchScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _isProcessing = false;
  XFile? _capturedImage;
  final ImagePicker _imagePicker = ImagePicker();
  final String _currentLanguage =
      'en'; // Default to English, can be changed based on app state

  // Enhanced language data with Moroccan context
  final Map<String, Map<String, String>> _languageData = {
    'en': {
      'help_text': 'Position product in frame or barcode in square',
      'analyzing': 'Analyzing Image...',
      'search_product': 'Search This Product',
      'retake': 'Retake',
      'permission_denied': 'Camera permission is required',
      'camera_error': 'Camera not available',
      'product_found': 'Product Found!',
      'no_product_found': 'No product found. Try again.',
      'searching_stores': 'Searching Moroccan stores...',
      'processing_image': 'Processing image with AI...',
    },
    'ar': {
      'help_text': 'ضع المنتج في الإطار أو الباركود في المربع',
      'analyzing': 'تحليل الصورة...',
      'search_product': 'البحث عن هذا المنتج',
      'retake': 'إعادة التقاط',
      'permission_denied': 'إذن الكاميرا مطلوب',
      'camera_error': 'الكاميرا غير متاحة',
      'product_found': 'تم العثور على المنتج!',
      'no_product_found': 'لم يتم العثور على منتج. حاول مرة أخرى.',
      'searching_stores': 'البحث في المتاجر المغربية...',
      'processing_image': 'معالجة الصورة بالذكاء الاصطناعي...',
    },
    'fr': {
      'help_text': 'Positionnez le produit dans le cadre ou le code-barres dans le carré',
      'analyzing': 'Analyse de l\'image...',
      'search_product': 'Rechercher ce produit',
      'retake': 'Reprendre',
      'permission_denied': 'L\'autorisation de la caméra est requise',
      'camera_error': 'Caméra non disponible',
      'product_found': 'Produit trouvé !',
      'no_product_found': 'Aucun produit trouvé. Réessayez.',
      'searching_stores': 'Recherche dans les magasins marocains...',
      'processing_image': 'Traitement de l\'image avec l\'IA...',
    },
  };

  // AI-powered product recognition
  Future<Map<String, dynamic>?> _analyzeImageWithAI(XFile imageFile) async {
    try {
      setState(() {
        _isProcessing = true;
      });

      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Call AI service for product recognition
      final apiService = ApiService();
      final result = await apiService.searchByImage(
        imageBase64: base64Image,
        language: _currentLanguage,
      );

      setState(() {
        _isProcessing = false;
      });

      return result;
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showError('Failed to analyze image: $e');
      return null;
    }
  }

  // Enhanced image capture with AI analysis
  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final XFile image = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = image;
      });

      // Analyze image with AI
      final aiResult = await _analyzeImageWithAI(image);
      
      if (aiResult != null && aiResult['products'] != null) {
        // Navigate to search results with AI-detected products
        Navigator.pushNamed(
          context,
          '/search-results-screen',
          arguments: {
            'ai_results': aiResult['products'],
            'search_query': aiResult['detected_product'] ?? 'Product from image',
            'source': 'camera',
          },
        );
      } else {
        // Show manual search option
        _showManualSearchDialog();
      }
    } catch (e) {
      _showError('Failed to capture image: $e');
    }
  }

  // Manual search dialog for when AI fails
  void _showManualSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_languageData[_currentLanguage]!['no_product_found']!),
        content: Text('Would you like to search manually?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _retakePhoto();
            },
            child: Text(_languageData[_currentLanguage]!['retake']!),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/search-results-screen');
            },
            child: Text('Search Manually'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    // Hide status bar for immersive experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    // Restore status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true; // Browser handles permissions
    return (await Permission.camera.request()).isGranted;
  }

  Future<void> _initializeCamera() async {
    try {
      if (!await _requestCameraPermission()) {
        _showError(_languageData[_currentLanguage]!['permission_denied']!);
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showError(_languageData[_currentLanguage]!['camera_error']!);
        return;
      }

      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first);

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      await _applySettings();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      _showError(_languageData[_currentLanguage]!['camera_error']!);
    }
  }

  Future<void> _applySettings() async {
    if (_cameraController == null) return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
    } catch (e) {
      // Ignore focus mode errors
    }

    if (!kIsWeb) {
      try {
        await _cameraController!.setFlashMode(FlashMode.auto);
      } catch (e) {
        // Ignore flash mode errors on unsupported devices
      }
    }
  }

  Future<void> _selectFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
        });
        _showImagePreview();
      }
    } catch (e) {
      _showError(_languageData[_currentLanguage]!['camera_error']!);
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || kIsWeb) return;

    try {
      setState(() {
        _isFlashOn = !_isFlashOn;
      });

      await _cameraController!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      // Flash not supported, revert state
      setState(() {
        _isFlashOn = false;
      });
    }
  }

  void _showImagePreview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ImagePreviewModal(
        image: _capturedImage!,
        onSearchProduct: _searchProduct,
        onRetake: _retakePhoto,
        currentLanguage: _currentLanguage,
        languageData: _languageData,
      ),
    );
  }

  void _searchProduct() {
    Navigator.pop(context); // Close preview modal
    Navigator.pushReplacementNamed(context, '/search-results-screen');
  }

  void _retakePhoto() {
    Navigator.pop(context); // Close preview modal
    setState(() {
      _capturedImage = null;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
      ),
    );
  }

  void _closeScreen() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
              ),
            ),

          // Overlay Guides
          if (_isCameraInitialized) ...[
            // Product frame guide
            Positioned(
              top: 20.h,
              left: 10.w,
              right: 10.w,
              child: Container(
                height: 40.h,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.lightTheme.primaryColor,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _languageData[_currentLanguage]!['help_text']!,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      backgroundColor: Colors.black.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // Barcode detection square
            Positioned(
              top: 25.h,
              right: 15.w,
              child: Container(
                width: 20.w,
                height: 10.h,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.warningLight,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],

          // Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: _closeScreen,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: CustomIconWidget(
                          iconName: 'close',
                          color: Colors.white,
                          size: 6.w,
                        ),
                      ),
                    ),
                    if (!kIsWeb)
                      GestureDetector(
                        onTap: _toggleFlash,
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: CustomIconWidget(
                            iconName: _isFlashOn ? 'flash_on' : 'flash_off',
                            color: _isFlashOn
                                ? AppTheme.warningLight
                                : Colors.white,
                            size: 6.w,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Control Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Gallery Button
                    GestureDetector(
                      onTap: _selectFromGallery,
                      child: Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: CustomIconWidget(
                          iconName: 'photo_library',
                          color: Colors.white,
                          size: 8.w,
                        ),
                      ),
                    ),

                    // Capture Button
                    GestureDetector(
                      onTap: _isProcessing ? null : _captureImage,
                      child: Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          color: _isProcessing
                              ? Colors.grey
                              : AppTheme.lightTheme.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                        ),
                        child: _isProcessing
                            ? CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                            : CustomIconWidget(
                                iconName: 'camera_alt',
                                color: Colors.white,
                                size: 10.w,
                              ),
                      ),
                    ),

                    // Spacer for symmetry
                    SizedBox(width: 14.w),
                  ],
                ),
              ),
            ),
          ),

          // Processing Overlay
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: AppTheme.lightTheme.primaryColor,
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        _languageData[_currentLanguage]!['analyzing']!,
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImagePreviewModal extends StatelessWidget {
  final XFile image;
  final VoidCallback onSearchProduct;
  final VoidCallback onRetake;
  final String currentLanguage;
  final Map<String, Map<String, String>> languageData;

  const _ImagePreviewModal({
    super.key,
    required this.image,
    required this.onSearchProduct,
    required this.onRetake,
    required this.currentLanguage,
    required this.languageData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Image preview
          Expanded(
            child: Container(
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb
                    ? Image.network(
                        image.path,
                        fit: BoxFit.contain,
                        width: double.infinity,
                      )
                    : CustomImageWidget(
                        imageUrl: image.path,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRetake,
                    child: Text(languageData[currentLanguage]!['retake']!),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: onSearchProduct,
                    child:
                        Text(languageData[currentLanguage]!['search_product']!),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
