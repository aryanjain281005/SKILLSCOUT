import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';

/// Auth Provider - Manages authentication state
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserProfile? _currentUser;
  bool _isLoading = false;
  String? _error;
  
  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  bool get isClient => _currentUser?.role == 'client';
  bool get isProvider => _currentUser?.role == 'provider';
  
  AuthProvider() {
    // Listen to auth state changes
    _setupAuthListener();
  }
  
  void _setupAuthListener() {
    SupabaseService.client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      debugPrint('Auth state changed: $event');
      
      if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.tokenRefreshed) {
        // User signed in or token refreshed, reload profile
        loadCurrentUser();
      } else if (event == AuthChangeEvent.signedOut) {
        // User signed out, clear data
        _currentUser = null;
        notifyListeners();
      }
    });
  }
  
  /// Load current user profile
  Future<void> loadCurrentUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Check if there's an active session
      if (!_authService.hasActiveSession()) {
        debugPrint('No active session found');
        _currentUser = null;
        _isLoading = false;
        notifyListeners();
        return;
      }
      
      debugPrint('Active session found, loading profile...');
      
      // Load user profile with retry logic
      int retryCount = 0;
      const maxRetries = 3;
      
      while (retryCount < maxRetries) {
        try {
          _currentUser = await _authService.getCurrentUserProfile();
          
          if (_currentUser != null) {
            debugPrint('Profile loaded successfully: ${_currentUser!.name}, Role: ${_currentUser!.role}');
            break;
          }
          
          retryCount++;
          if (retryCount < maxRetries) {
            debugPrint('Profile not found, retry $retryCount/$maxRetries');
            await Future.delayed(Duration(milliseconds: 500 * retryCount));
          }
        } catch (e) {
          retryCount++;
          if (retryCount >= maxRetries) {
            throw e;
          }
          debugPrint('Error loading profile, retry $retryCount/$maxRetries: $e');
          await Future.delayed(Duration(milliseconds: 500 * retryCount));
        }
      }
      
      // Only sign out if we're absolutely sure there's no profile after retries
      if (_currentUser == null && _authService.currentUser != null) {
        debugPrint('⚠️ Profile not found after retries, clearing session');
        await _authService.signOut();
      }
    } catch (e) {
      debugPrint('Error in loadCurrentUser: $e');
      _error = e.toString();
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Sign up with email
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      debugPrint('📝 Starting sign up process...');
      
      final response = await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        role: role,
        phone: phone,
      );
      
      if (response.user == null) {
        throw Exception('Sign up failed - no user created');
      }
      
      debugPrint('⏳ Waiting for profile creation...');
      
      // Wait for the profile to be created by the database trigger
      // Try multiple times with delays
      int attempts = 0;
      const maxAttempts = 5;
      
      while (attempts < maxAttempts) {
        await Future.delayed(Duration(milliseconds: 500 + (attempts * 300)));
        await loadCurrentUser();
        
        if (_currentUser != null) {
          debugPrint('✅ Profile created and loaded successfully!');
          return true;
        }
        
        attempts++;
        debugPrint('⏳ Profile not ready yet, attempt $attempts/$maxAttempts');
      }
      
      // If profile still not created after all attempts
      if (_currentUser == null) {
        debugPrint('⚠️ Profile not created after $maxAttempts attempts');
        throw Exception('Account created but profile setup incomplete. Please try logging in.');
      }
      
      return true;
      
    } catch (e) {
      debugPrint('❌ Sign up error: $e');
      
      // Clean error message (remove "Exception: " prefix)
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      
      _error = errorMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Sign in with email
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      debugPrint('🔑 Starting sign in process...');
      
      final response = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Sign in failed - no user returned');
      }
      
      debugPrint('⏳ Loading user profile...');
      
      // Load user profile with retry logic
      int attempts = 0;
      const maxAttempts = 3;
      
      while (attempts < maxAttempts) {
        await loadCurrentUser();
        
        if (_currentUser != null) {
          debugPrint('✅ Sign in complete! Welcome ${_currentUser!.name}');
          return true;
        }
        
        attempts++;
        if (attempts < maxAttempts) {
          debugPrint('⏳ Profile not loaded, retry $attempts/$maxAttempts');
          await Future.delayed(Duration(milliseconds: 500 * attempts));
        }
      }
      
      // If profile not loaded after retries
      if (_currentUser == null) {
        throw Exception('Could not load user profile. Please try again.');
      }
      
      return true;
      
    } catch (e) {
      debugPrint('❌ Sign in error: $e');
      
      // Clean error message (remove "Exception: " prefix)
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      
      _error = errorMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Sign in with phone (send OTP)
  Future<bool> signInWithPhone({required String phone}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _authService.signInWithPhone(phone: phone);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Verify phone OTP
  Future<bool> verifyPhoneOTP({
    required String phone,
    required String otp,
    required String name,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _authService.verifyPhoneOTP(
        phone: phone,
        otp: otp,
        name: name,
        role: role,
      );
      
      // Wait a moment for the profile to be created
      await Future.delayed(const Duration(seconds: 1));
      await loadCurrentUser();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _authService.signOut();
      _currentUser = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Update profile
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? bio,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return false;
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _authService.updateProfile(
        userId: _currentUser!.id,
        name: name,
        phone: phone,
        bio: bio,
        photoUrl: photoUrl,
      );
      
      _currentUser = _currentUser!.copyWith(
        name: name,
        phone: phone,
        bio: bio,
        photoUrl: photoUrl,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
