import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import 'supabase_service.dart';

/// Authentication Service - Handles user authentication
class AuthService {
  final SupabaseClient _supabase = SupabaseService.client;
  
  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
  }) async {
    try {
      // Validate inputs
      if (email.trim().isEmpty) {
        throw Exception('Email cannot be empty');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }
      if (name.trim().isEmpty) {
        throw Exception('Name cannot be empty');
      }
      
      debugPrint('🔐 Attempting sign up for: $email');
      
      final response = await _supabase.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {
          'name': name.trim(),
          'role': role,
          'phone': phone?.trim(),
        },
      );
      
      if (response.user == null) {
        throw Exception('Sign up failed - no user returned');
      }
      
      debugPrint('✅ Sign up successful! User ID: ${response.user!.id}');
      
      // Profile will be created automatically by database trigger
      return response;
    } on AuthException catch (e) {
      debugPrint('❌ Auth error during sign up: ${e.message} (${e.statusCode})');
      
      // Provide user-friendly error messages
      if (e.statusCode == '422' || e.message.toLowerCase().contains('already registered')) {
        throw Exception('This email is already registered. Please sign in instead.');
      } else if (e.message.toLowerCase().contains('invalid email')) {
        throw Exception('Please enter a valid email address');
      } else if (e.message.toLowerCase().contains('weak password')) {
        throw Exception('Password is too weak. Use at least 6 characters.');
      } else if (e.message.toLowerCase().contains('rate limit')) {
        throw Exception('Too many attempts. Please try again later.');
      }
      
      throw Exception('Sign up failed: ${e.message}');
    } catch (e) {
      debugPrint('❌ Unexpected error during sign up: $e');
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }
  
  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (email.trim().isEmpty) {
        throw Exception('Email cannot be empty');
      }
      if (password.isEmpty) {
        throw Exception('Password cannot be empty');
      }
      
      debugPrint('🔐 Attempting sign in for: $email');
      
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Sign in failed - no user returned');
      }
      
      debugPrint('✅ Sign in successful! User ID: ${response.user!.id}');
      return response;
      
    } on AuthException catch (e) {
      debugPrint('❌ Auth error during sign in: ${e.message} (${e.statusCode})');
      
      // Provide user-friendly error messages
      if (e.message.toLowerCase().contains('invalid login') || 
          e.message.toLowerCase().contains('invalid credentials')) {
        throw Exception('Invalid email or password. Please try again.');
      } else if (e.message.toLowerCase().contains('email not confirmed')) {
        throw Exception('Please verify your email before signing in.');
      } else if (e.message.toLowerCase().contains('too many requests')) {
        throw Exception('Too many attempts. Please try again later.');
      }
      
      throw Exception('Sign in failed: ${e.message}');
    } catch (e) {
      debugPrint('❌ Unexpected error during sign in: $e');
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }
  
  /// Sign in with phone OTP
  Future<void> signInWithPhone({required String phone}) async {
    await _supabase.auth.signInWithOtp(
      phone: phone,
      channel: OtpChannel.sms,
    );
  }
  
  /// Verify phone OTP
  Future<AuthResponse> verifyPhoneOTP({
    required String phone,
    required String otp,
    required String name,
    required String role,
  }) async {
    final response = await _supabase.auth.verifyOTP(
      type: OtpType.sms,
      token: otp,
      phone: phone,
    );
    
    // Update user metadata after verification
    if (response.user != null) {
      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            'name': name,
            'role': role,
            'phone': phone,
          },
        ),
      );
    }
    
    return response;
  }
  
  /// Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
  
  /// Check if there's an active session
  bool hasActiveSession() {
    return _supabase.auth.currentSession != null;
  }
  
  /// Get current user
  User? get currentUser => _supabase.auth.currentUser;
  
  /// Get current user profile
  Future<UserProfile?> getCurrentUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        debugPrint('⚠️ No current user ID found');
        return null;
      }
      
      debugPrint('📥 Fetching profile for user: $userId');
      
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (response == null) {
        debugPrint('⚠️ No profile found in database for user: $userId');
        return null;
      }
      
      debugPrint('✅ Profile fetched successfully');
      return UserProfile.fromJson(response);
      
    } catch (e) {
      debugPrint('❌ Error fetching profile: $e');
      return null;
    }
  }
  
  /// Update user profile
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? phone,
    String? bio,
    String? photoUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (phone != null) updates['phone'] = phone;
    if (bio != null) updates['bio'] = bio;
    if (photoUrl != null) updates['photo_url'] = photoUrl;
    
    await _supabase
        .from('profiles')
        .update(updates)
        .eq('id', userId);
  }
  
  /// Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('email')
          .eq('email', email)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }
}
