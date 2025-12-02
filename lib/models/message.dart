/// Message Model for real-time chat
class Message {
  final String id;
  final String bookingId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  
  // Additional fields
  String? senderName;
  
  Message({
    required this.id,
    required this.bookingId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.senderName,
  });
  
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      senderId: json['sender_id'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      senderName: json['sender_name'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'sender_id': senderId,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
