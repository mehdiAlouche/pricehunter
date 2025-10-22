import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CustomImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final BoxFit fit;

  /// Optional widget to show when the image fails to load.
  /// If null, a default asset image is shown.
  final Widget? errorWidget;

  const CustomImageWidget({
    super.key,
    required this.imageUrl,
    this.width = 60,
    this.height = 60,
    this.fit = BoxFit.cover,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    // Handle empty string and null
    final String effectiveImageUrl = (imageUrl == null || imageUrl!.isEmpty)
        ? 'https://images.unsplash.com/photo-1584824486509-112e4181ff6b?q=80&w=2940&auto=format&fit=crop'
        : imageUrl!;

    // Debug: Print the image URL
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      print('🖼️ Loading image: ${imageUrl!.substring(0, imageUrl!.length > 50 ? 50 : imageUrl!.length)}...');
    } else {
      print('⚠️ No image URL provided, using placeholder');
    }

    return CachedNetworkImage(
      imageUrl: effectiveImageUrl,
      width: width,
      height: height,
      fit: fit,

      // Use caller-supplied widget if provided, else fallback asset.
      errorWidget: (context, url, error) {
        print('❌ Image load error: $error');
        print('   URL: $url');
        return errorWidget ??
            Image.asset(
              "assets/images/no-image.jpg",
              fit: fit,
              width: width,
              height: height,
            );
      },

      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
