/// Booking Model
class Booking {
  final String id;
  final String userId;
  final String providerId;
  final String serviceId;
  final DateTime scheduledTime;
  final String status; // 'pending', 'confirmed', 'completed', 'cancelled'
  final DateTime createdAt;
  
  // Additional fields for display
  String? serviceName;
  String? serviceImage;
  double? servicePrice;
  String? userName;
  String? userPhone;
  String? providerName;
  String? providerPhone;
  
  // Additional properties for compatibility
  String? get serviceTitle => serviceName;
  DateTime get scheduledDate => scheduledTime;
  double get totalPrice => servicePrice != null && _hours != null ? servicePrice! * _hours! : (servicePrice ?? 0.0);
  double get hours => _hours ?? 1.0; // Support decimal hours
  String? notes;
  double? _hours;
  
  Booking({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.scheduledTime,
    required this.status,
    required this.createdAt,
    this.serviceName,
    this.serviceImage,
    this.servicePrice,
    this.userName,
    this.userPhone,
    this.providerName,
    this.providerPhone,
    this.notes,
    double? hours,
  }) : _hours = hours;
  
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      providerId: json['provider_id'] as String,
      serviceId: json['service_id'] as String,
      scheduledTime: DateTime.parse(json['scheduled_time'] as String),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      serviceName: json['service_name'] as String?,
      serviceImage: json['service_image'] as String?,
      servicePrice: (json['service_price'] as num?)?.toDouble(),
      userName: json['user_name'] as String?,
      userPhone: json['user_phone'] as String?,
      providerName: json['provider_name'] as String?,
      providerPhone: json['provider_phone'] as String?,
      hours: (json['hours'] as num?)?.toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'provider_id': providerId,
      'service_id': serviceId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}
