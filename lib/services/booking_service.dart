import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/booking.dart';
import '../core/constants/app_constants.dart';
import 'supabase_service.dart';

/// Booking Service - Handles booking lifecycle
class BookingService {
  final SupabaseClient _supabase = SupabaseService.client;
  final _uuid = const Uuid();
  
  /// Create a new booking
  Future<Booking> createBooking({
    required String serviceId,
    required String providerId,
    required DateTime scheduledTime,
    double? hours,
    String? notes,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    final bookingId = _uuid.v4();
    
    final data = {
      'id': bookingId,
      'user_id': userId,
      'provider_id': providerId,
      'service_id': serviceId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': AppConstants.bookingPending,
      'created_at': DateTime.now().toIso8601String(),
      // hours column removed - not in database schema yet
      // if (hours != null) 'hours': hours,
      if (notes != null) 'notes': notes,
    };
    
    await _supabase.from('bookings').insert(data);
    return Booking.fromJson(data);
  }
  
  /// Get bookings for a user (client)
  Future<List<Booking>> getUserBookings(String userId) async {
    final response = await _supabase
        .from('bookings')
        .select('''
          *,
          services(title, image_url, price),
          profiles!bookings_provider_id_fkey(name, phone)
        ''')
        .eq('user_id', userId)
        .order('scheduled_time', ascending: false);
    
    return (response as List).map((json) {
      final booking = Booking.fromJson(json);
      if (json['services'] != null) {
        booking.serviceName = json['services']['title'];
        booking.serviceImage = json['services']['image_url'];
        booking.servicePrice = (json['services']['price'] as num?)?.toDouble();
      }
      if (json['profiles'] != null) {
        booking.providerName = json['profiles']['name'];
        booking.providerPhone = json['profiles']['phone'];
      }
      return booking;
    }).toList();
  }
  
  /// Get bookings for a provider
  Future<List<Booking>> getProviderBookings(String providerId) async {
    final response = await _supabase
        .from('bookings')
        .select('''
          *,
          services(title, image_url, price),
          profiles!bookings_user_id_fkey(name, phone)
        ''')
        .eq('provider_id', providerId)
        .order('scheduled_time', ascending: false);
    
    return (response as List).map((json) {
      final booking = Booking.fromJson(json);
      if (json['services'] != null) {
        booking.serviceName = json['services']['title'];
        booking.serviceImage = json['services']['image_url'];
        booking.servicePrice = (json['services']['price'] as num?)?.toDouble();
      }
      if (json['profiles'] != null) {
        booking.userName = json['profiles']['name'];
        booking.userPhone = json['profiles']['phone'];
      }
      return booking;
    }).toList();
  }
  
  /// Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    final response = await _supabase
        .from('bookings')
        .select('''
          *,
          services(title, image_url, price),
          profiles!bookings_user_id_fkey(name, phone)
        ''')
        .eq('id', bookingId)
        .maybeSingle();
    
    if (response == null) return null;
    
    final booking = Booking.fromJson(response);
    if (response['services'] != null) {
      booking.serviceName = response['services']['title'];
      booking.serviceImage = response['services']['image_url'];
      booking.servicePrice = (response['services']['price'] as num?)?.toDouble();
    }
    if (response['profiles'] != null) {
      booking.userName = response['profiles']['name'];
      booking.userPhone = response['profiles']['phone'];
    }
    return booking;
  }
  
  /// Update booking status
  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _supabase
        .from('bookings')
        .update({'status': status})
        .eq('id', bookingId);
  }
  
  /// Accept booking (Provider)
  Future<void> acceptBooking(String bookingId) async {
    await updateBookingStatus(bookingId, AppConstants.bookingConfirmed);
  }
  
  /// Decline/Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    await updateBookingStatus(bookingId, AppConstants.bookingCancelled);
  }
  
  /// Complete booking (Provider)
  Future<void> completeBooking(String bookingId) async {
    await updateBookingStatus(bookingId, AppConstants.bookingCompleted);
  }
  
  /// Get pending bookings for provider
  Future<List<Booking>> getPendingBookings(String providerId) async {
    final response = await _supabase
        .from('bookings')
        .select('''
          *,
          services(title, image_url, price),
          profiles!bookings_user_id_fkey(name, phone)
        ''')
        .eq('provider_id', providerId)
        .eq('status', AppConstants.bookingPending)
        .order('scheduled_time', ascending: true);
    
    return (response as List).map((json) {
      final booking = Booking.fromJson(json);
      if (json['services'] != null) {
        booking.serviceName = json['services']['title'];
        booking.serviceImage = json['services']['image_url'];
        booking.servicePrice = (json['services']['price'] as num?)?.toDouble();
      }
      if (json['profiles'] != null) {
        booking.userName = json['profiles']['name'];
        booking.userPhone = json['profiles']['phone'];
      }
      return booking;
    }).toList();
  }
  
  /// Get confirmed bookings for provider
  Future<List<Booking>> getConfirmedBookings(String providerId) async {
    final response = await _supabase
        .from('bookings')
        .select('''
          *,
          services(title, image_url, price),
          profiles!bookings_user_id_fkey(name, phone)
        ''')
        .eq('provider_id', providerId)
        .eq('status', AppConstants.bookingConfirmed)
        .order('scheduled_time', ascending: true);
    
    return (response as List).map((json) {
      final booking = Booking.fromJson(json);
      if (json['services'] != null) {
        booking.serviceName = json['services']['title'];
        booking.serviceImage = json['services']['image_url'];
        booking.servicePrice = (json['services']['price'] as num?)?.toDouble();
      }
      if (json['profiles'] != null) {
        booking.userName = json['profiles']['name'];
        booking.userPhone = json['profiles']['phone'];
      }
      return booking;
    }).toList();
  }
  
  /// Check if booking can be reviewed
  Future<bool> canReviewBooking(String bookingId) async {
    final booking = await getBookingById(bookingId);
    if (booking == null || !booking.isCompleted) return false;
    
    // Check if review already exists
    final existingReview = await _supabase
        .from('reviews')
        .select()
        .eq('booking_id', bookingId)
        .maybeSingle();
    
    return existingReview == null;
  }
}
