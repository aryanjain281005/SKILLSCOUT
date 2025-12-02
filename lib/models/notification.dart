/// Notification Model
class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type; // 'booking_accepted', 'booking_cancelled', 'booking_completed', 'message'
  final DateTime createdAt;
  final bool isRead;
  final String? bookingId;
  final String? senderId;
  
  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.bookingId,
    this.senderId,
  });
  
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
      bookingId: json['booking_id'] as String?,
      senderId: json['sender_id'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
      if (bookingId != null) 'booking_id': bookingId,
      if (senderId != null) 'sender_id': senderId,
    };
  }
}
