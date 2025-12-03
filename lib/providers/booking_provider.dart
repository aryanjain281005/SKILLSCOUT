import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';
import '../services/notification_service.dart';
import '../core/constants/app_constants.dart';

/// Booking Provider - Manages bookings state
class BookingProvider with ChangeNotifier {
  final BookingService _bookingService = BookingService();
  final NotificationService _notificationService = NotificationService();
  
  List<Booking> _myBookings = [];
  List<Booking> _pendingBookings = [];
  List<Booking> _confirmedBookings = [];
  bool _isLoading = false;
  String? _error;
  RealtimeChannel? _bookingChannel;
  
  List<Booking> get myBookings => _myBookings;
  List<Booking> get pendingBookings => _pendingBookings;
  List<Booking> get confirmedBookings => _confirmedBookings;
  List<Booking> get providerBookings => _myBookings; // Alias for provider bookings
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Load my bookings (current user - client side)
  Future<void> loadMyBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Get current authenticated user from Supabase
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) {
        _error = 'User not authenticated';
        _myBookings = [];
        return;
      }
      
      // Load bookings for the current user (client)
      _myBookings = await _bookingService.getUserBookings(currentUser.id);
      
      // Set up real-time subscription for booking updates
      _setupClientRealtimeSubscription(currentUser.id);
      
      print('DEBUG: Loaded ${_myBookings.length} bookings for user ${currentUser.id}');
    } catch (e) {
      _error = e.toString();
      print('DEBUG: Error loading bookings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Update booking status
  Future<bool> updateBookingStatus(String bookingId, String newStatus) async {
    try {
      if (newStatus == 'confirmed') {
        return await acceptBooking(bookingId);
      } else if (newStatus == 'cancelled') {
        return await cancelBooking(bookingId);
      } else if (newStatus == 'completed') {
        return await completeBooking(bookingId);
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  /// Load user bookings (client)
  Future<void> loadUserBookings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _myBookings = await _bookingService.getUserBookings(userId);
      
      // Set up real-time subscription for booking updates (client side)
      _setupClientRealtimeSubscription(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Set up real-time subscription for client booking updates
  void _setupClientRealtimeSubscription(String userId) {
    try {
      // Remove existing subscription if any
      _bookingChannel?.unsubscribe();
      
      print('DEBUG: Setting up real-time subscription for user: $userId');
      
      // Subscribe to bookings table for this user
      _bookingChannel = Supabase.instance.client
          .channel('user_bookings_$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
            callback: (payload) {
              print('DEBUG: Real-time client booking update detected!');
              print('DEBUG: Payload: ${payload.newRecord}');
              _handleClientRealtimeBookingUpdate(payload.newRecord);
            },
          )
          .subscribe();
      
      print('DEBUG: Client real-time subscription established');
    } catch (e) {
      print('Error setting up client real-time subscription: $e');
    }
  }
  
  /// Handle real-time booking update for client
  void _handleClientRealtimeBookingUpdate(Map<String, dynamic> data) {
    try {
      print('DEBUG: Processing client booking update from real-time');
      final updatedBooking = Booking.fromJson(data);
      
      // Update in _myBookings
      final myIndex = _myBookings.indexWhere((b) => b.id == updatedBooking.id);
      if (myIndex != -1) {
        _myBookings[myIndex] = updatedBooking;
        print('DEBUG: Updated client booking in _myBookings at index $myIndex');
        notifyListeners();
        print('DEBUG: Client booking update processed and UI notified');
      }
    } catch (e) {
      print('Error handling client real-time booking update: $e');
    }
  }
  
  /// Load provider bookings
  Future<void> loadProviderBookings(String providerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final allBookings = await _bookingService.getProviderBookings(providerId);
      _myBookings = allBookings;
      
      // Set up real-time subscription for new bookings
      _setupRealtimeSubscription(providerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Set up real-time subscription for booking updates
  void _setupRealtimeSubscription(String providerId) {
    try {
      // Remove existing subscription if any
      _bookingChannel?.unsubscribe();
      
      print('DEBUG: Setting up real-time subscription for provider: $providerId');
      
      // Subscribe to bookings table for this provider
      _bookingChannel = Supabase.instance.client
          .channel('provider_bookings_$providerId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'provider_id',
              value: providerId,
            ),
            callback: (payload) {
              print('DEBUG: Real-time booking insert detected!');
              print('DEBUG: Payload: ${payload.newRecord}');
              _handleRealtimeBookingInsert(payload.newRecord);
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'provider_id',
              value: providerId,
            ),
            callback: (payload) {
              print('DEBUG: Real-time booking update detected!');
              print('DEBUG: Payload: ${payload.newRecord}');
              _handleRealtimeBookingUpdate(payload.newRecord);
            },
          )
          .subscribe();
      
      print('DEBUG: Real-time subscription established');
    } catch (e) {
      print('Error setting up real-time subscription: $e');
    }
  }
  
  /// Handle real-time booking insert
  void _handleRealtimeBookingInsert(Map<String, dynamic> data) {
    try {
      print('DEBUG: Processing new booking from real-time insert');
      final newBooking = Booking.fromJson(data);
      
      // Check if booking already exists
      final existingIndex = _myBookings.indexWhere((b) => b.id == newBooking.id);
      
      if (existingIndex == -1) {
        // Add new booking to the beginning of the list
        _myBookings.insert(0, newBooking);
        print('DEBUG: Added new booking to _myBookings. Total bookings: ${_myBookings.length}');
        
        // Also add to pending bookings if it's pending
        if (newBooking.status == AppConstants.bookingStatusPending) {
          _pendingBookings.insert(0, newBooking);
          print('DEBUG: Added to pending bookings');
        }
        
        notifyListeners();
        print('DEBUG: notifyListeners() called - UI should update');
      } else {
        print('DEBUG: Booking already exists, skipping insert');
      }
    } catch (e) {
      print('Error handling real-time booking insert: $e');
    }
  }
  
  /// Handle real-time booking update
  void _handleRealtimeBookingUpdate(Map<String, dynamic> data) {
    try {
      print('DEBUG: Processing booking update from real-time');
      final updatedBooking = Booking.fromJson(data);
      
      // Update in _myBookings
      final myIndex = _myBookings.indexWhere((b) => b.id == updatedBooking.id);
      if (myIndex != -1) {
        _myBookings[myIndex] = updatedBooking;
        print('DEBUG: Updated booking in _myBookings at index $myIndex');
      }
      
      // Update in _pendingBookings
      final pendingIndex = _pendingBookings.indexWhere((b) => b.id == updatedBooking.id);
      if (updatedBooking.status == AppConstants.bookingStatusPending) {
        if (pendingIndex == -1) {
          _pendingBookings.insert(0, updatedBooking);
        } else {
          _pendingBookings[pendingIndex] = updatedBooking;
        }
      } else if (pendingIndex != -1) {
        _pendingBookings.removeAt(pendingIndex);
      }
      
      // Update in _confirmedBookings
      final confirmedIndex = _confirmedBookings.indexWhere((b) => b.id == updatedBooking.id);
      if (updatedBooking.status == AppConstants.bookingStatusConfirmed) {
        if (confirmedIndex == -1) {
          _confirmedBookings.insert(0, updatedBooking);
        } else {
          _confirmedBookings[confirmedIndex] = updatedBooking;
        }
      } else if (confirmedIndex != -1) {
        _confirmedBookings.removeAt(confirmedIndex);
      }
      
      notifyListeners();
      print('DEBUG: Booking update processed and UI notified');
    } catch (e) {
      print('Error handling real-time booking update: $e');
    }
  }
  
  /// Load pending bookings (provider)
  Future<void> loadPendingBookings(String providerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _pendingBookings = await _bookingService.getPendingBookings(providerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Load confirmed bookings (provider)
  Future<void> loadConfirmedBookings(String providerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _confirmedBookings = await _bookingService.getConfirmedBookings(providerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Create booking
  Future<bool> createBooking({
    required String serviceId,
    required String providerId,
    required DateTime scheduledTime,
    double? hours,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _bookingService.createBooking(
        serviceId: serviceId,
        providerId: providerId,
        scheduledTime: scheduledTime,
        hours: hours,
        notes: notes,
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
  
  /// Accept booking (provider)
  Future<bool> acceptBooking(String bookingId) async {
    try {
      print('DEBUG: acceptBooking called for bookingId: $bookingId');
      await _bookingService.acceptBooking(bookingId);
      print('DEBUG: Service call successful');
      
      // Find the booking in _myBookings (used by provider home screen)
      final myBookingIndex = _myBookings.indexWhere((b) => b.id == bookingId);
      print('DEBUG: Found booking at index: $myBookingIndex in _myBookings (total: ${_myBookings.length})');
      
      if (myBookingIndex != -1) {
        final oldBooking = _myBookings[myBookingIndex];
        print('DEBUG: Old booking status: ${oldBooking.status}');
        
        // Create updated booking with confirmed status
        final updatedBooking = Booking(
          id: oldBooking.id,
          userId: oldBooking.userId,
          providerId: oldBooking.providerId,
          serviceId: oldBooking.serviceId,
          scheduledTime: oldBooking.scheduledTime,
          status: AppConstants.bookingStatusConfirmed, // Update status to confirmed
          createdAt: oldBooking.createdAt,
          serviceName: oldBooking.serviceName,
          serviceImage: oldBooking.serviceImage,
          servicePrice: oldBooking.servicePrice,
          userName: oldBooking.userName,
          userPhone: oldBooking.userPhone,
          providerName: oldBooking.providerName,
          providerPhone: oldBooking.providerPhone,
          notes: oldBooking.notes,
          hours: oldBooking.hours,
        );
        
        print('DEBUG: New booking status: ${updatedBooking.status}');
        
        // Update in _myBookings
        _myBookings[myBookingIndex] = updatedBooking;
        print('DEBUG: Updated _myBookings at index $myBookingIndex');
        
        // Also update _pendingBookings and _confirmedBookings for consistency
        _pendingBookings.removeWhere((b) => b.id == bookingId);
        _confirmedBookings.removeWhere((b) => b.id == bookingId);
        _confirmedBookings.insert(0, updatedBooking);
        print('DEBUG: Updated _pendingBookings and _confirmedBookings');
        
        // Verify the update
        final confirmedCount = _myBookings.where((b) => b.status == AppConstants.bookingStatusConfirmed).length;
        final pendingCount = _myBookings.where((b) => b.status == AppConstants.bookingStatusPending).length;
        print('DEBUG: After update - Confirmed: $confirmedCount, Pending: $pendingCount');
        
        // Create notification for the client
        try {
          await _notificationService.createNotification(
            userId: oldBooking.userId,
            title: 'Booking Accepted! 🎉',
            message: 'Your booking for ${oldBooking.serviceName ?? "service"} has been accepted by ${oldBooking.providerName ?? "the provider"}. You can now chat with them!',
            type: 'booking_accepted',
            bookingId: bookingId,
          );
        } catch (e) {
          // Don't fail the whole operation if notification fails
          print('Failed to create notification: $e');
        }
      } else {
        print('DEBUG: Booking not found in _myBookings!');
      }
      
      print('DEBUG: Calling notifyListeners()');
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  /// Cancel booking
  Future<bool> cancelBooking(String bookingId) async {
    try {
      await _bookingService.cancelBooking(bookingId);
      
      // Update local state - find and update the booking status instead of removing
      final bookingIndex = _myBookings.indexWhere((b) => b.id == bookingId);
      if (bookingIndex != -1) {
        final oldBooking = _myBookings[bookingIndex];
        // Create updated booking with cancelled status
        final cancelledBooking = Booking(
          id: oldBooking.id,
          userId: oldBooking.userId,
          providerId: oldBooking.providerId,
          serviceId: oldBooking.serviceId,
          scheduledTime: oldBooking.scheduledTime,
          status: AppConstants.bookingStatusCancelled, // Update status to cancelled
          createdAt: oldBooking.createdAt,
          serviceName: oldBooking.serviceName,
          serviceImage: oldBooking.serviceImage,
          servicePrice: oldBooking.servicePrice,
          userName: oldBooking.userName,
          userPhone: oldBooking.userPhone,
          providerName: oldBooking.providerName,
          providerPhone: oldBooking.providerPhone,
          notes: oldBooking.notes,
          hours: oldBooking.hours,
        );
        _myBookings[bookingIndex] = cancelledBooking;
      }
      
      // Remove from pending/confirmed lists
      _pendingBookings.removeWhere((b) => b.id == bookingId);
      _confirmedBookings.removeWhere((b) => b.id == bookingId);
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  /// Complete booking (provider)
  Future<bool> completeBooking(String bookingId) async {
    try {
      await _bookingService.completeBooking(bookingId);
      
      // Update local state
      _confirmedBookings.removeWhere((b) => b.id == bookingId);
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    // Clean up real-time subscription
    _bookingChannel?.unsubscribe();
    super.dispose();
  }
}
