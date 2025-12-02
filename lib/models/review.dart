/// Review Model
class Review {
  final String id;
  final String bookingId;
  final String userId;
  final String providerId;
  final String serviceId;
  final double rating;
  final String comment;
  final DateTime createdAt;
  
  // Rating breakdown (1-5 each)
  final double? qualityRating;
  final double? speedRating;
  final double? communicationRating;
  final double? valueRating;
  
  // Additional fields for display
  String? userName;
  String? userPhoto;
  String? serviceName;
  
  // Provider response
  String? providerResponse;
  DateTime? responseDate;
  
  // Engagement metrics
  int helpfulCount;
  bool isVerifiedBooking;
  List<String>? images; // Review images
  
  Review({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.qualityRating,
    this.speedRating,
    this.communicationRating,
    this.valueRating,
    this.userName,
    this.userPhoto,
    this.serviceName,
    this.providerResponse,
    this.responseDate,
    this.helpfulCount = 0,
    this.isVerifiedBooking = true,
    this.images,
  });
  
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      userId: json['user_id'] as String,
      providerId: json['provider_id'] as String,
      serviceId: json['service_id'] as String? ?? '',
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      qualityRating: (json['quality_rating'] as num?)?.toDouble(),
      speedRating: (json['speed_rating'] as num?)?.toDouble(),
      communicationRating: (json['communication_rating'] as num?)?.toDouble(),
      valueRating: (json['value_rating'] as num?)?.toDouble(),
      userName: json['user_name'] as String?,
      userPhoto: json['user_photo'] as String?,
      serviceName: json['service_name'] as String?,
      providerResponse: json['provider_response'] as String?,
      responseDate: json['response_date'] != null 
        ? DateTime.parse(json['response_date'] as String) 
        : null,
      helpfulCount: json['helpful_count'] as int? ?? 0,
      isVerifiedBooking: json['is_verified_booking'] as bool? ?? true,
      images: json['images'] != null 
        ? List<String>.from(json['images'] as List) 
        : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'user_id': userId,
      'provider_id': providerId,
      'service_id': serviceId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'quality_rating': qualityRating,
      'speed_rating': speedRating,
      'communication_rating': communicationRating,
      'value_rating': valueRating,
      'provider_response': providerResponse,
      'response_date': responseDate?.toIso8601String(),
      'helpful_count': helpfulCount,
      'is_verified_booking': isVerifiedBooking,
      'images': images,
    };
  }
  
  // Calculate average of sub-ratings
  double get averageSubRating {
    final ratings = [
      qualityRating,
      speedRating,
      communicationRating,
      valueRating,
    ].where((r) => r != null).map((r) => r!).toList();
    
    if (ratings.isEmpty) return rating;
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }
  
  // Check if provider has responded
  bool get hasResponse => providerResponse != null && providerResponse!.isNotEmpty;
}
