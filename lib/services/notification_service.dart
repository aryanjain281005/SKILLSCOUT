import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/notification.dart';
import 'supabase_service.dart';

/// Notification Service - Handles in-app notifications
class NotificationService {
  final SupabaseClient _supabase = SupabaseService.client;
  final _uuid = const Uuid();
  
  /// Create a notification
  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? bookingId,
    String? senderId,
  }) async {
    final notificationId = _uuid.v4();
    
    await _supabase.from('notifications').insert({
      'id': notificationId,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'created_at': DateTime.now().toIso8601String(),
      'is_read': false,
      if (bookingId != null) 'booking_id': bookingId,
      if (senderId != null) 'sender_id': senderId,
    });
  }
  
  /// Get notifications for a user
  Future<List<AppNotification>> getUserNotifications(String userId) async {
    final response = await _supabase
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    
    return (response as List)
        .map((json) => AppNotification.fromJson(json))
        .toList();
  }
  
  /// Get unread notifications count
  Future<int> getUnreadCount(String userId) async {
    final response = await _supabase
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    
    return (response as List).length;
  }
  
  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }
  
  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }
  
  /// Listen to real-time notifications
  RealtimeChannel subscribeToNotifications(String userId, Function(AppNotification) onNotification) {
    return _supabase
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final notification = AppNotification.fromJson(payload.newRecord);
            onNotification(notification);
          },
        )
        .subscribe();
  }
  
  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    await _supabase
        .from('notifications')
        .delete()
        .eq('id', notificationId);
  }
}
