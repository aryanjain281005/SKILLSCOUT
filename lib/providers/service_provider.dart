import 'package:flutter/foundation.dart';
import '../models/service.dart';
import '../services/service_service.dart';

/// Service Provider - Manages services state
class ServiceProvider with ChangeNotifier {
  final ServiceService _serviceService = ServiceService();
  
  List<Service> _services = [];
  List<Service> _myServices = [];
  bool _isLoading = false;
  String? _error;
  
  List<Service> get services => _services;
  List<Service> get myServices => _myServices;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Load all services
  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _services = await _serviceService.getAllServices();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Load services by category
  Future<void> loadServicesByCategory(String category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _services = await _serviceService.getServicesByCategory(category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Search services
  Future<void> searchServices(String keyword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _services = await _serviceService.searchServices(keyword);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Load my services (provider)
  Future<void> loadMyServices(String providerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _myServices = await _serviceService.getServicesByProvider(providerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Create service
  Future<bool> createService({
    required String title,
    required String category,
    required String description,
    required double price,
    String? imageUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final service = await _serviceService.createService(
        title: title,
        category: category,
        description: description,
        price: price,
        imageUrl: imageUrl,
      );
      _myServices.insert(0, service);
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
  
  /// Delete service
  Future<bool> deleteService(String serviceId) async {
    try {
      await _serviceService.deleteService(serviceId);
      _myServices.removeWhere((s) => s.id == serviceId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  /// Get service by ID
  Future<Service?> getServiceById(String serviceId) async {
    try {
      return await _serviceService.getServiceById(serviceId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
  
  /// Get service reviews
  Future<List<dynamic>> getServiceReviews(String serviceId) async {
    try {
      // Return empty list for now - reviews will be implemented later
      return [];
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
