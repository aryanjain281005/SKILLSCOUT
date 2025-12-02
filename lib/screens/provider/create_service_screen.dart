import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/service_provider.dart';

/// Create Service Screen - Provider can create new service offerings
class CreateServiceScreen extends StatefulWidget {
  const CreateServiceScreen({super.key});

  @override
  State<CreateServiceScreen> createState() => _CreateServiceScreenState();
}

class _CreateServiceScreenState extends State<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  
  String _selectedCategory = AppConstants.serviceCategories.first;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _createService() async {
    print('DEBUG: _createService called');
    if (!_formKey.currentState!.validate()) {
      print('DEBUG: Form validation failed');
      return;
    }

    print('DEBUG: Form validated, setting _isLoading to true');
    setState(() => _isLoading = true);

    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    
    // Use provided image URL or generate a default based on category
    String imageUrl = _imageUrlController.text.trim();
    if (imageUrl.isEmpty) {
      imageUrl = _getDefaultImageUrl(_selectedCategory);
    }
    
    print('DEBUG: Calling serviceProvider.createService');
    final success = await serviceProvider.createService(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      price: double.parse(_priceController.text),
      imageUrl: imageUrl,
    );

    print('DEBUG: createService returned: $success');
    if (!mounted) return;

    if (success) {
      print('DEBUG: Service created successfully!');
      UIUtils.showSuccess(context, 'Service created successfully!');
      Navigator.of(context).pop(true); // Return true to refresh provider home
    } else {
      print('DEBUG: Service creation failed: ${serviceProvider.error}');
      UIUtils.showError(context, serviceProvider.error ?? 'Failed to create service');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Service'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  'Tell us about your service',
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                
                const SizedBox(height: 8),
                
                Text(
                  'Provide details to help clients find and book your service',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ).animate().fadeIn(delay: 100.ms),
                
                const SizedBox(height: 32),
                
                // Service Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Service Title *',
                    hintText: 'e.g., Professional House Cleaning',
                    prefixIcon: Icon(Icons.title),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a service title';
                    }
                    if (value.length < 5) {
                      return 'Title must be at least 5 characters';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 20),
                
                // Category Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: AppConstants.serviceCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(
                            AppConstants.categoryIcons[category],
                            size: 20,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Text(category),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 20),
                
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    hintText: 'Describe your service, experience, and what\'s included...',
                    prefixIcon: Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide a description';
                    }
                    if (value.length < 20) {
                      return 'Description must be at least 20 characters';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 20),
                
                // Price
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price per Hour *',
                    hintText: '0.00',
                    prefixIcon: Icon(Icons.currency_rupee),
                    prefixText: '₹',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a price';
                    }
                    final price = double.tryParse(value);
                    if (price == null || price <= 0) {
                      return 'Please enter a valid price';
                    }
                    if (price < 50) {
                      return 'Minimum price is ₹50';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 12),
                
                // Commission Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.accentColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Platform fee: 10% per completed booking',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 600.ms),
                
                const SizedBox(height: 20),
                
                // Image URL (Optional)
                TextFormField(
                  controller: _imageUrlController,
                  decoration: InputDecoration(
                    labelText: 'Service Image URL (Optional)',
                    hintText: 'https://example.com/image.jpg',
                    prefixIcon: const Icon(Icons.image),
                    helperText: 'Leave blank for default category image',
                    helperMaxLines: 2,
                  ),
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final uri = Uri.tryParse(value);
                      if (uri == null || !uri.hasScheme || (!value.startsWith('http://') && !value.startsWith('https://'))) {
                        return 'Please enter a valid URL';
                      }
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 700.ms).slideX(begin: -0.1, end: 0),
                
                const SizedBox(height: 32),
                
                // Create Button
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _createService,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Create Service'),
                  ),
                ).animate().fadeIn(delay: 700.ms).scale(delay: 700.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  /// Get default image URL based on category
  String _getDefaultImageUrl(String category) {
    // Map categories to Unsplash image URLs for better quality
    final imageMap = {
      'Home Cleaning': 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800',
      'Plumbing': 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800',
      'Electrical': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800',
      'Carpentry': 'https://images.unsplash.com/photo-1590947403968-9850471f4eaf?w=800',
      'Painting': 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800',
      'Gardening': 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=800',
      'Tutoring': 'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=800',
      'Fitness Training': 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800',
      'Beauty Services': 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
      'Pet Care': 'https://images.unsplash.com/photo-1450778869180-41d0601e046e?w=800',
      'Catering': 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800',
      'Photography': 'https://images.unsplash.com/photo-1542038784456-1ea8e935640e?w=800',
      'Moving Services': 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800',
      'Auto Repair': 'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?w=800',
      'IT Support': 'https://images.unsplash.com/photo-1484788984921-03950022c9ef?w=800',
    };
    
    return imageMap[category] ?? 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800';
  }
}
