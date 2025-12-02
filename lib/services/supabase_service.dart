import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/supabase_constants.dart';
import '../models/review.dart';

/// Supabase Service - Handles all Supabase interactions
class SupabaseService {
  static SupabaseClient? _client;
  
  /// Initialize Supabase with persistent auth
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConstants.supabaseUrl,
      anonKey: SupabaseConstants.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
        // localStorage will use secure storage by default on mobile
      ),
      storageOptions: const StorageClientOptions(
        retryAttempts: 3,
      ),
      debug: kDebugMode, // Enable debug logging in debug mode
    );
    _client = Supabase.instance.client;
    
    // Check for existing session
    final session = _client?.auth.currentSession;
    if (session != null) {
      debugPrint('✅ Existing session found! User ID: ${session.user.id}');
      debugPrint('✅ Access token expires at: ${session.expiresAt}');
    } else {
      debugPrint('ℹ️ No existing session found');
    }
  }
  
  /// Get Supabase client instance
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call SupabaseService.initialize() first.');
    }
    return _client!;
  }
  
  /// Check if user is authenticated
  static bool get isAuthenticated => client.auth.currentUser != null;
  
  /// Get current user
  static User? get currentUser => client.auth.currentUser;
  
  /// Get current user ID
  static String? get currentUserId => currentUser?.id;
  
  // ============= Review Methods =============
  
  /// Create a new review
  Future<void> createReview(Review review) async {
    try {
      await client.from('reviews').insert(review.toJson());
    } catch (e) {
      throw Exception('Failed to create review: $e');
    }
  }
  
  /// Get reviews for a provider
  Future<List<Review>> getProviderReviews(String providerId) async {
    try {
      final response = await client
          .from('reviews')
          .select('''
            *,
            users!reviews_user_id_fkey(name, image),
            services!reviews_service_id_fkey(name)
          ''')
          .eq('provider_id', providerId)
          .order('created_at', ascending: false);
      
      return (response as List).map((json) {
        final review = Review.fromJson(json);
        review.userName = json['users']?['name'];
        review.userPhoto = json['users']?['image'];
        review.serviceName = json['services']?['name'];
        return review;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get reviews: $e');
    }
  }
  
  /// Get reviews for a specific service
  Future<List<Review>> getServiceReviews(String serviceId) async {
    try {
      final response = await client
          .from('reviews')
          .select('''
            *,
            users!reviews_user_id_fkey(name, image)
          ''')
          .eq('service_id', serviceId)
          .order('created_at', ascending: false);
      
      return (response as List).map((json) {
        final review = Review.fromJson(json);
        review.userName = json['users']?['name'];
        review.userPhoto = json['users']?['image'];
        return review;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get service reviews: $e');
    }
  }
  
  /// Check if user has reviewed a booking
  Future<bool> hasReviewed(String bookingId, String userId) async {
    try {
      final response = await client
          .from('reviews')
          .select('id')
          .eq('booking_id', bookingId)
          .eq('user_id', userId)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      return false;
    }
  }
  
  /// Get review by booking ID
  Future<Review?> getReviewByBooking(String bookingId) async {
    try {
      final response = await client
          .from('reviews')
          .select('''
            *,
            users!reviews_user_id_fkey(name, image),
            services!reviews_service_id_fkey(name)
          ''')
          .eq('booking_id', bookingId)
          .maybeSingle();
      
      if (response == null) return null;
      
      final review = Review.fromJson(response);
      review.userName = response['users']?['name'];
      review.userPhoto = response['users']?['image'];
      review.serviceName = response['services']?['name'];
      return review;
    } catch (e) {
      return null;
    }
  }
  
  /// Add provider response to review
  Future<void> respondToReview(String reviewId, String response) async {
    try {
      await client
          .from('reviews')
          .update({
            'provider_response': response,
            'response_date': DateTime.now().toIso8601String(),
          })
          .eq('id', reviewId);
    } catch (e) {
      throw Exception('Failed to respond to review: $e');
    }
  }
  
  /// Get average rating for provider
  Future<double> getProviderAverageRating(String providerId) async {
    try {
      final reviews = await getProviderReviews(providerId);
      if (reviews.isEmpty) return 0.0;
      
      final sum = reviews.map((r) => r.rating).reduce((a, b) => a + b);
      return sum / reviews.length;
    } catch (e) {
      return 0.0;
    }
  }
}
