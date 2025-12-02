import 'package:flutter/material.dart';

/// App-wide Constants
class AppConstants {
  // User Roles
  static const String roleClient = 'client';
  static const String roleProvider = 'provider';
  
  // Booking Status
  static const String bookingPending = 'pending';
  static const String bookingConfirmed = 'confirmed';
  static const String bookingCompleted = 'completed';
  static const String bookingCancelled = 'cancelled';
  
  // Booking Status (alternative names for consistency)
  static const String bookingStatusPending = 'pending';
  static const String bookingStatusConfirmed = 'confirmed';
  static const String bookingStatusCompleted = 'completed';
  static const String bookingStatusCancelled = 'cancelled';
  
  // Service Categories
  static const List<String> serviceCategories = [
    'Cleaning',
    'Plumbing',
    'Electrical',
    'Carpentry',
    'Painting',
    'Gardening',
    'Tutoring',
    'Photography',
    'Catering',
    'Beauty & Spa',
    'Fitness',
    'Home Repairs',
    'Moving & Packing',
    'AC Repair',
    'Appliance Repair',
  ];
  
  // Category Icons
  static const Map<String, IconData> categoryIcons = {
    'Cleaning': Icons.cleaning_services,
    'Plumbing': Icons.plumbing,
    'Electrical': Icons.electrical_services,
    'Carpentry': Icons.carpenter,
    'Painting': Icons.format_paint,
    'Gardening': Icons.yard,
    'Tutoring': Icons.school,
    'Photography': Icons.camera_alt,
    'Catering': Icons.restaurant,
    'Beauty & Spa': Icons.spa,
    'Fitness': Icons.fitness_center,
    'Home Repairs': Icons.home_repair_service,
    'Moving & Packing': Icons.local_shipping,
    'AC Repair': Icons.ac_unit,
    'Appliance Repair': Icons.build,
  };
  
  // Commission Rate (10%)
  static const double commissionRate = 0.10;
  
  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
}
