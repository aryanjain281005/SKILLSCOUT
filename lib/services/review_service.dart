import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/review.dart';
import 'supabase_service.dart';

/// Review Service - Handles reviews and ratings
class ReviewService {
  final SupabaseClient _supabase = SupabaseService.client;
  final _uuid = const Uuid();
  
  /// Create a review
  Future<Review> createReview({
    required String bookingId,
    required String providerId,
    required int rating,
    required String comment,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    final reviewId = _uuid.v4();
    
    final data = {
      'id': reviewId,
      'booking_id': bookingId,
      'user_id': userId,
      'provider_id': providerId,
      'rating': rating,
      'comment': comment,
      'created_at': DateTime.now().toIso8601String(),
    };
    
    await _supabase.from('reviews').insert(data);
    
    // Update provider's overall rating
    await _updateProviderRating(providerId);
    
    return Review.fromJson(data);
  }
  
  /// Get reviews for a provider
  Future<List<Review>> getProviderReviews(String providerId) async {
    final response = await _supabase
        .from('reviews')
        .select('''
          *,
          profiles!reviews_user_id_fkey(name, photo_url)
        ''')
        .eq('provider_id', providerId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) {
      final review = Review.fromJson(json);
      if (json['profiles'] != null) {
        review.userName = json['profiles']['name'];
        review.userPhoto = json['profiles']['photo_url'];
      }
      return review;
    }).toList();
  }
  
  /// Get review for a booking
  Future<Review?> getBookingReview(String bookingId) async {
    final response = await _supabase
        .from('reviews')
        .select('''
          *,
          profiles!reviews_user_id_fkey(name, photo_url)
        ''')
        .eq('booking_id', bookingId)
        .maybeSingle();
    
    if (response == null) return null;
    
    final review = Review.fromJson(response);
    if (response['profiles'] != null) {
      review.userName = response['profiles']['name'];
      review.userPhoto = response['profiles']['photo_url'];
    }
    return review;
  }
  
  /// Update provider's average rating
  Future<void> _updateProviderRating(String providerId) async {
    final reviews = await _supabase
        .from('reviews')
        .select('rating')
        .eq('provider_id', providerId);
    
    if (reviews.isEmpty) return;
    
    final totalRating = (reviews as List).fold<double>(
      0.0,
      (sum, review) => sum + (review['rating'] as num).toDouble(),
    );
    final avgRating = totalRating / reviews.length;
    
    // Update all services by this provider
    await _supabase
        .from('services')
        .update({
          'rating': avgRating,
          'reviews_count': reviews.length,
        })
        .eq('provider_id', providerId);
  }
  
  /// Get provider's average rating
  Future<double> getProviderAverageRating(String providerId) async {
    final reviews = await _supabase
        .from('reviews')
        .select('rating')
        .eq('provider_id', providerId);
    
    if (reviews.isEmpty) return 0.0;
    
    final totalRating = (reviews as List).fold<double>(
      0.0,
      (sum, review) => sum + (review['rating'] as num).toDouble(),
    );
    
    return totalRating / reviews.length;
  }
}
