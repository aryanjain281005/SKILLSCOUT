import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/service.dart';
import 'supabase_service.dart';

/// Service Management - Handles CRUD operations for services
class ServiceService {
  final SupabaseClient _supabase = SupabaseService.client;
  final _uuid = const Uuid();
  
  /// Create a new service
  Future<Service> createService({
    required String title,
    required String category,
    required String description,
    required double price,
    String? imageUrl,
  }) async {
    final providerId = _supabase.auth.currentUser!.id;
    final serviceId = _uuid.v4();
    
    final data = {
      'id': serviceId,
      'provider_id': providerId,
      'title': title,
      'category': category,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'rating': 0.0,
      'reviews_count': 0,
      'created_at': DateTime.now().toIso8601String(),
    };
    
    await _supabase.from('services').insert(data);
    return Service.fromJson(data);
  }
  
  /// Get all services
  Future<List<Service>> getAllServices() async {
    final response = await _supabase
        .from('services')
        .select('''
          *,
          profiles!services_provider_id_fkey(name, photo_url)
        ''')
        .order('created_at', ascending: false);
    
    return (response as List).map((json) {
      final service = Service.fromJson(json);
      if (json['profiles'] != null) {
        service.providerName = json['profiles']['name'];
        service.providerPhoto = json['profiles']['photo_url'];
      }
      return service;
    }).toList();
  }
  
  /// Get services by category
  Future<List<Service>> getServicesByCategory(String category) async {
    final response = await _supabase
        .from('services')
        .select('''
          *,
          profiles!services_provider_id_fkey(name, photo_url)
        ''')
        .eq('category', category)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) {
      final service = Service.fromJson(json);
      if (json['profiles'] != null) {
        service.providerName = json['profiles']['name'];
        service.providerPhoto = json['profiles']['photo_url'];
      }
      return service;
    }).toList();
  }
  
  /// Search services by keyword
  Future<List<Service>> searchServices(String keyword) async {
    final response = await _supabase
        .from('services')
        .select('''
          *,
          profiles!services_provider_id_fkey(name, photo_url)
        ''')
        .or('title.ilike.%$keyword%,description.ilike.%$keyword%,category.ilike.%$keyword%')
        .order('created_at', ascending: false);
    
    return (response as List).map((json) {
      final service = Service.fromJson(json);
      if (json['profiles'] != null) {
        service.providerName = json['profiles']['name'];
        service.providerPhoto = json['profiles']['photo_url'];
      }
      return service;
    }).toList();
  }
  
  /// Get services by provider
  Future<List<Service>> getServicesByProvider(String providerId) async {
    final response = await _supabase
        .from('services')
        .select()
        .eq('provider_id', providerId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => Service.fromJson(json)).toList();
  }
  
  /// Get service by ID
  Future<Service?> getServiceById(String serviceId) async {
    final response = await _supabase
        .from('services')
        .select('''
          *,
          profiles!services_provider_id_fkey(name, photo_url, phone)
        ''')
        .eq('id', serviceId)
        .maybeSingle();
    
    if (response == null) return null;
    
    final service = Service.fromJson(response);
    if (response['profiles'] != null) {
      service.providerName = response['profiles']['name'];
      service.providerPhoto = response['profiles']['photo_url'];
    }
    return service;
  }
  
  /// Update service
  Future<void> updateService({
    required String serviceId,
    String? title,
    String? category,
    String? description,
    double? price,
    String? imageUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (title != null) updates['title'] = title;
    if (category != null) updates['category'] = category;
    if (description != null) updates['description'] = description;
    if (price != null) updates['price'] = price;
    if (imageUrl != null) updates['image_url'] = imageUrl;
    
    await _supabase
        .from('services')
        .update(updates)
        .eq('id', serviceId);
  }
  
  /// Delete service
  Future<void> deleteService(String serviceId) async {
    await _supabase
        .from('services')
        .delete()
        .eq('id', serviceId);
  }
  
  /// Update service rating (called after new review)
  Future<void> updateServiceRating(String serviceId) async {
    // This should be done by a database trigger, but we can also do it manually
    final reviews = await _supabase
        .from('reviews')
        .select('rating')
        .eq('provider_id', (await getServiceById(serviceId))!.providerId);
    
    if (reviews.isEmpty) return;
    
    final totalRating = (reviews as List).fold<double>(
      0.0,
      (sum, review) => sum + (review['rating'] as num).toDouble(),
    );
    final avgRating = totalRating / reviews.length;
    
    await _supabase
        .from('services')
        .update({
          'rating': avgRating,
          'reviews_count': reviews.length,
        })
        .eq('id', serviceId);
  }
}
