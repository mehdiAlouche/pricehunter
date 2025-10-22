class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String description;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final Map<String, dynamic> specifications;
  final List<StorePrice> storePrices;
  final PriceHistory priceHistory;
  final bool isFavorite;
  final String? barcode;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.description,
    required this.images,
    required this.rating,
    required this.reviewCount,
    required this.specifications,
    required this.storePrices,
    required this.priceHistory,
    this.isFavorite = false,
    this.barcode,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  // Get best price
  StorePrice? get bestPrice {
    if (storePrices.isEmpty) return null;
    return storePrices.reduce((a, b) => a.price < b.price ? a : b);
  }

  // Get price range
  String get priceRange {
    if (storePrices.isEmpty) return 'N/A';
    final prices = storePrices.map((sp) => sp.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    return '${minPrice.toStringAsFixed(0)} - ${maxPrice.toStringAsFixed(0)} MAD';
  }

  // Get average price
  double get averagePrice {
    if (storePrices.isEmpty) return 0;
    final total = storePrices.fold(0.0, (sum, sp) => sum + sp.price);
    return total / storePrices.length;
  }

  // Check if product is on sale
  bool get isOnSale {
    return storePrices.any((sp) => sp.originalPrice != null && sp.price < sp.originalPrice!);
  }

  // Get discount percentage
  double? get maxDiscount {
    double? maxDiscount;
    for (final storePrice in storePrices) {
      if (storePrice.originalPrice != null) {
        final discount = ((storePrice.originalPrice! - storePrice.price) / storePrice.originalPrice!) * 100;
        if (maxDiscount == null || discount > maxDiscount) {
          maxDiscount = discount;
        }
      }
    }
    return maxDiscount;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle both snake_case (backend) and camelCase (frontend) format
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      images: json['image_url'] != null 
          ? [json['image_url']] 
          : List<String>.from(json['images'] ?? []),
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 0,
      specifications: json['specifications'] ?? {},
      storePrices: (json['storePrices'] as List?)
          ?.map((sp) => StorePrice.fromJson(sp))
          .toList() ?? 
          (json['store_prices'] as List?)
          ?.map((sp) => StorePrice.fromJson(sp))
          .toList() ?? [],
      priceHistory: json['priceHistory'] != null 
          ? PriceHistory.fromJson(json['priceHistory'])
          : json['price_history'] != null
          ? PriceHistory.fromJson(json['price_history'])
          : PriceHistory.fromJson({}),
      isFavorite: json['isFavorite'] ?? json['is_favorite'] ?? false,
      barcode: json['barcode'],
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'])
          : json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'description': description,
      'images': images,
      'rating': rating,
      'reviewCount': reviewCount,
      'specifications': specifications,
      'storePrices': storePrices.map((sp) => sp.toJson()).toList(),
      'priceHistory': priceHistory.toJson(),
      'isFavorite': isFavorite,
      'barcode': barcode,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    String? category,
    String? description,
    List<String>? images,
    double? rating,
    int? reviewCount,
    Map<String, dynamic>? specifications,
    List<StorePrice>? storePrices,
    PriceHistory? priceHistory,
    bool? isFavorite,
    String? barcode,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      description: description ?? this.description,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      specifications: specifications ?? this.specifications,
      storePrices: storePrices ?? this.storePrices,
      priceHistory: priceHistory ?? this.priceHistory,
      isFavorite: isFavorite ?? this.isFavorite,
      barcode: barcode ?? this.barcode,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class StorePrice {
  final String storeName;
  final String storeId;
  final double price;
  final double? originalPrice;
  final bool availability;
  final String? availabilityStatus;
  final String? shippingInfo;
  final String? purchaseUrl;
  final double? storeRating;
  final int? storeReviewCount;
  final DateTime lastUpdated;

  StorePrice({
    required this.storeName,
    required this.storeId,
    required this.price,
    this.originalPrice,
    required this.availability,
    this.availabilityStatus,
    this.shippingInfo,
    this.purchaseUrl,
    this.storeRating,
    this.storeReviewCount,
    required this.lastUpdated,
  });

  // Get discount percentage
  double? get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return null;
    return ((originalPrice! - price) / originalPrice!) * 100;
  }

  // Check if product is on sale
  bool get isOnSale => originalPrice != null && price < originalPrice!;

  factory StorePrice.fromJson(Map<String, dynamic> json) {
    return StorePrice(
      storeName: json['store_name'] ?? json['storeName'] ?? '',
      storeId: json['store_id'] ?? json['storeId'] ?? json['id']?.toString() ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      originalPrice: json['original_price']?.toDouble() ?? json['originalPrice']?.toDouble(),
      availability: json['in_stock'] ?? json['availability'] ?? false,
      availabilityStatus: json['availability_status'] ?? json['availabilityStatus'],
      shippingInfo: json['shipping_info'] ?? json['shippingInfo'],
      purchaseUrl: json['url'] ?? json['purchase_url'] ?? json['purchaseUrl'],
      storeRating: json['store_rating']?.toDouble() ?? json['storeRating']?.toDouble(),
      storeReviewCount: json['store_review_count'] ?? json['storeReviewCount'],
      lastUpdated: json['last_updated'] != null 
          ? DateTime.parse(json['last_updated'])
          : json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storeName': storeName,
      'storeId': storeId,
      'price': price,
      'originalPrice': originalPrice,
      'availability': availability,
      'availabilityStatus': availabilityStatus,
      'shippingInfo': shippingInfo,
      'purchaseUrl': purchaseUrl,
      'storeRating': storeRating,
      'storeReviewCount': storeReviewCount,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }
}

class PriceHistory {
  final List<PricePoint> pricePoints;
  final double? lowestPrice;
  final double? highestPrice;
  final DateTime? lowestPriceDate;
  final DateTime? highestPriceDate;

  PriceHistory({
    required this.pricePoints,
    this.lowestPrice,
    this.highestPrice,
    this.lowestPriceDate,
    this.highestPriceDate,
  });

  // Get price trend (increasing, decreasing, stable)
  String get priceTrend {
    if (pricePoints.length < 2) return 'stable';
    
    final recent = pricePoints.take(3).map((p) => p.price).toList();
    final older = pricePoints.skip(pricePoints.length - 3).map((p) => p.price).toList();
    
    if (recent.isEmpty || older.isEmpty) return 'stable';
    
    final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
    final olderAvg = older.reduce((a, b) => a + b) / older.length;
    
    if (recentAvg > olderAvg * 1.05) return 'increasing';
    if (recentAvg < olderAvg * 0.95) return 'decreasing';
    return 'stable';
  }

  factory PriceHistory.fromJson(Map<String, dynamic> json) {
    return PriceHistory(
      pricePoints: (json['pricePoints'] as List?)
          ?.map((pp) => PricePoint.fromJson(pp))
          .toList() ?? [],
      lowestPrice: json['lowestPrice']?.toDouble(),
      highestPrice: json['highestPrice']?.toDouble(),
      lowestPriceDate: json['lowestPriceDate'] != null 
          ? DateTime.parse(json['lowestPriceDate']) 
          : null,
      highestPriceDate: json['highestPriceDate'] != null 
          ? DateTime.parse(json['highestPriceDate']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pricePoints': pricePoints.map((pp) => pp.toJson()).toList(),
      'lowestPrice': lowestPrice,
      'highestPrice': highestPrice,
      'lowestPriceDate': lowestPriceDate?.toIso8601String(),
      'highestPriceDate': highestPriceDate?.toIso8601String(),
    };
  }
}

class PricePoint {
  final DateTime date;
  final double price;
  final String? storeName;

  PricePoint({
    required this.date,
    required this.price,
    this.storeName,
  });

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      date: DateTime.parse(json['date']),
      price: (json['price'] ?? 0.0).toDouble(),
      storeName: json['storeName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'price': price,
      'storeName': storeName,
    };
  }
}
