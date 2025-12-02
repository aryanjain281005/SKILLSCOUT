import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';
import 'supabase_service.dart';

/// Chat Service - Handles real-time messaging
class ChatService {
  final SupabaseClient _supabase = SupabaseService.client;
  final _uuid = const Uuid();
  
  /// Send a message
  Future<Message> sendMessage({
    required String bookingId,
    required String text,
  }) async {
    final senderId = _supabase.auth.currentUser!.id;
    final messageId = _uuid.v4();
    
    final data = {
      'id': messageId,
      'booking_id': bookingId,
      'sender_id': senderId,
      'text': text,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    await _supabase.from('messages').insert(data);
    return Message.fromJson(data);
  }
  
  /// Get messages for a booking
  Future<List<Message>> getMessages(String bookingId) async {
    final response = await _supabase
        .from('messages')
        .select('''
          *,
          profiles!messages_sender_id_fkey(name)
        ''')
        .eq('booking_id', bookingId)
        .order('timestamp', ascending: true);
    
    return (response as List).map((json) {
      final message = Message.fromJson(json);
      if (json['profiles'] != null) {
        message.senderName = json['profiles']['name'];
      }
      return message;
    }).toList();
  }
  
  /// Subscribe to real-time messages
  RealtimeChannel subscribeToMessages(
    String bookingId,
    void Function(Message) onNewMessage,
  ) {
    return _supabase
        .channel('messages:$bookingId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'booking_id',
            value: bookingId,
          ),
          callback: (payload) {
            final message = Message.fromJson(payload.newRecord);
            onNewMessage(message);
          },
        )
        .subscribe();
  }
  
  /// Unsubscribe from messages
  Future<void> unsubscribeFromMessages(RealtimeChannel channel) async {
    await _supabase.removeChannel(channel);
  }
}
