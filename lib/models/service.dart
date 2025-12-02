/// Service Model
class Service {
  final String id;
  final String providerId;
  final String title;
  final String category;
  final String description;
  final double price;
  final String? imageUrl;
  final double rating;
  final int reviewsCount;
  final DateTime createdAt;
  final bool isActive;
  
  // Additional fields for display
  String? providerName;
  String? providerPhoto;
  
  Service({
    required this.id,
    required this.providerId,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    this.imageUrl,
    this.rating = 0.0,
    this.reviewsCount = 0,
    required this.createdAt,
    this.isActive = true,
    this.providerName,
    this.providerPhoto,
  });
  
  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String,
      providerId: json['provider_id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      isActive: (json['is_active'] as bool?) ?? true,
      providerName: json['provider_name'] as String?,
      providerPhoto: json['provider_photo'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'title': title,
      'category': category,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'rating': rating,
      'reviews_count': reviewsCount,
      'created_at': createdAt.toIso8601String(),
      'is_active': isActive,
    };
  }
}
