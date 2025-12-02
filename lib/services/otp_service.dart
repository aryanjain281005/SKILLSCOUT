import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

/// OTP Service - Manages OTP generation and verification for service completion
class OTPService {
  final _supabase = Supabase.instance.client;
  
  /// Generate and store OTP for booking completion
  Future<String> generateCompletionOTP(String bookingId, String userId) async {
    try {
      // Generate 6-digit OTP
      final otp = _generateOTP();
      final expiresAt = DateTime.now().add(const Duration(minutes: 10));
      
      print('DEBUG: Generating OTP for booking: $bookingId');
      print('DEBUG: OTP: $otp');
      
      // Store OTP in database
      await _supabase.from('booking_otps').upsert({
        'booking_id': bookingId,
        'user_id': userId,
        'otp': otp,
        'expires_at': expiresAt.toIso8601String(),
        'is_used': false,
        'created_at': DateTime.now().toIso8601String(),
      });
      
      print('DEBUG: OTP stored successfully');
      return otp;
    } catch (e) {
      print('Error generating OTP: $e');
      rethrow;
    }
  }
  
  /// Verify OTP entered by provider
  Future<bool> verifyCompletionOTP(String bookingId, String enteredOTP) async {
    try {
      print('DEBUG: Verifying OTP for booking: $bookingId');
      print('DEBUG: Entered OTP: $enteredOTP');
      
      // Fetch OTP record
      final response = await _supabase
          .from('booking_otps')
          .select()
          .eq('booking_id', bookingId)
          .eq('otp', enteredOTP)
          .eq('is_used', false)
          .maybeSingle();
      
      if (response == null) {
        print('DEBUG: No matching OTP found');
        return false;
      }
      
      // Check if expired
      final expiresAt = DateTime.parse(response['expires_at'] as String);
      if (DateTime.now().isAfter(expiresAt)) {
        print('DEBUG: OTP expired');
        return false;
      }
      
      // Mark as used
      await _supabase
          .from('booking_otps')
          .update({'is_used': true, 'used_at': DateTime.now().toIso8601String()})
          .eq('booking_id', bookingId)
          .eq('otp', enteredOTP);
      
      print('DEBUG: OTP verified successfully');
      return true;
    } catch (e) {
      print('Error verifying OTP: $e');
      return false;
    }
  }
  
  /// Generate random 6-digit OTP
  String _generateOTP() {
    final random = Random();
    final otp = (100000 + random.nextInt(900000)).toString();
    return otp;
  }
  
  /// Get OTP for display (client side)
  Future<String?> getOTPForBooking(String bookingId) async {
    try {
      final response = await _supabase
          .from('booking_otps')
          .select('otp')
          .eq('booking_id', bookingId)
          .eq('is_used', false)
          .maybeSingle();
      
      return response?['otp'] as String?;
    } catch (e) {
      print('Error getting OTP: $e');
      return null;
    }
  }
}
