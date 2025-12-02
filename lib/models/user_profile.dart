/// User Profile Model
class UserProfile {
  final String id;
  final String role; // 'client' or 'provider'
  final String? name;
  final String? phone;
  final String? email;
  final String? photoUrl;
  final String? bio;
  final DateTime createdAt;
  
  UserProfile({
    required this.id,
    required this.role,
    this.name,
    this.phone,
    this.email,
    this.photoUrl,
    this.bio,
    required this.createdAt,
  });
  
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      role: json['role'] as String,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      photoUrl: json['photo_url'] as String?,
      bio: json['bio'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'name': name,
      'phone': phone,
      'email': email,
      'photo_url': photoUrl,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    String? bio,
  }) {
    return UserProfile(
      id: id,
      role: role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt,
    );
  }
}
