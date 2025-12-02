import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../providers/service_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/service.dart';
import '../../models/review.dart';
import 'provider_detail_screen.dart';

/// Service Detail Screen with Booking
class ServiceDetailScreen extends StatefulWidget {
  final String serviceId;
  
  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  Service? _service;
  List<dynamic> _reviews = [];
  bool _isLoading = true;
  
  DateTime _selectedDate = DateTime.now();
  late TimeOfDay _selectedTime;
  final _hoursController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Default time to current time + 1 hour to ensure it's in the future
    final now = DateTime.now();
    final futureTime = now.add(const Duration(hours: 1));
    _selectedTime = TimeOfDay(hour: futureTime.hour, minute: futureTime.minute);
    _loadServiceDetails();
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadServiceDetails() async {
    setState(() => _isLoading = true);
    
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    final service = await serviceProvider.getServiceById(widget.serviceId);
    
    if (service != null) {
      // Load reviews
      final reviews = await serviceProvider.getServiceReviews(widget.serviceId);
      
      if (mounted) {
        setState(() {
          _service = service;
          _reviews = reviews;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
        UIUtils.showError(context, 'Service not found');
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _bookService() async {
    print('DEBUG: _bookService called');
    if (_service == null) {
      print('DEBUG: Service is null');
      return;
    }
    
    // Validate hours
    final bookingHours = double.tryParse(_hoursController.text);
    print('DEBUG: bookingHours = $bookingHours');
    if (bookingHours == null || bookingHours < 0.5) {
      UIUtils.showError(context, 'Please enter valid hours (minimum 0.5)');
      return;
    }

    // Combine date and time
    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    print('DEBUG: scheduledDateTime = $scheduledDateTime');
    print('DEBUG: Current time = ${DateTime.now()}');

    // Check if date is in the past
    if (scheduledDateTime.isBefore(DateTime.now())) {
      print('DEBUG: Datetime is in the past! Showing error and returning.');
      if (mounted) {
        UIUtils.showError(context, 'Please select a future date and time');
      }
      return;
    }

    print('DEBUG: Datetime validation passed. Starting booking creation...');
    try {
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      final notes = _notesController.text.trim();
      
      print('DEBUG: Calling createBooking with serviceId=${widget.serviceId}, providerId=${_service!.providerId}');
      final success = await bookingProvider.createBooking(
        serviceId: widget.serviceId,
        providerId: _service!.providerId,
        scheduledTime: scheduledDateTime,
        hours: bookingHours,
        notes: notes.isEmpty ? null : notes,
      );

      print('DEBUG: createBooking returned: $success');
      if (!mounted) return;

      // Close the booking sheet first
      Navigator.of(context).pop();

      if (success) {
        print('DEBUG: Showing success message');
        UIUtils.showSuccess(context, 'Booking created successfully! Waiting for provider confirmation.');
        // Refresh the page
        Navigator.of(context).pop();
      } else {
        print('DEBUG: Booking failed: ${bookingProvider.error}');
        UIUtils.showError(context, bookingProvider.error ?? 'Failed to create booking. Please try again.');
      }
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      print('DEBUG: Stack trace: ${StackTrace.current}');
      if (mounted) {
        Navigator.of(context).pop(); // Close booking sheet
        UIUtils.showError(context, 'Error: ${e.toString()}');
      }
    }
  }

  void _showBookingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BookingSheet(
        service: _service!,
        selectedDate: _selectedDate,
        selectedTime: _selectedTime,
        hoursController: _hoursController,
        notesController: _notesController,
        onDateChanged: (date) => setState(() => _selectedDate = date),
        onTimeSelect: _selectTime,
        onBook: _bookService,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Service not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'service_${_service!.id}',
                child: Image.network(
                  _service!.imageUrl ?? '',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service Info
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _service!.category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                      
                      const SizedBox(height: 12),
                      
                      // Title
                      Text(
                        _service!.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
                      
                      const SizedBox(height: 12),
                      
                      // Rating & Price
                      Row(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                _service!.rating.toStringAsFixed(1),
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                ' (${_reviews.length} reviews)',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            '${FormatUtils.formatCurrency(_service!.price)}/hr',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 200.ms),
                      
                      const SizedBox(height: 24),
                      
                      // Description
                      Text(
                        'About this service',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _service!.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Provider Info Card
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProviderDetailScreen(
                                providerId: _service!.providerId,
                                providerName: _service!.providerName ?? 'Provider',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primaryColor.withOpacity(0.1),
                                AppTheme.secondaryColor.withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _service!.providerName ?? 'Service Provider',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.stars,
                                          size: 14,
                                          color: AppTheme.primaryColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'View Professional Profile',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: AppTheme.primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                      
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      
                      // Reviews Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reviews (${_reviews.length})',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      if (_reviews.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              'No reviews yet',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        )
                      else
                        ..._reviews.take(3).map((review) => _ReviewCard(review: review)),
                      
                      const SizedBox(height: 100), // Space for button
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _showBookingSheet,
              child: const Text('Book Now'),
            ),
          ),
        ),
      ).animate().slideY(begin: 1, end: 0, delay: 300.ms),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Text(
                  (review.userName ?? 'U').substring(0, 1).toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName ?? 'Anonymous',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < review.rating ? Icons.star : Icons.star_border,
                          size: 16,
                          color: Colors.amber,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormatter.formatDate(review.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.comment!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingSheet extends StatefulWidget {
  final Service service;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final TextEditingController hoursController;
  final TextEditingController notesController;
  final Function(DateTime) onDateChanged;
  final VoidCallback onTimeSelect;
  final Future<void> Function() onBook;

  const _BookingSheet({
    required this.service,
    required this.selectedDate,
    required this.selectedTime,
    required this.hoursController,
    required this.notesController,
    required this.onDateChanged,
    required this.onTimeSelect,
    required this.onBook,
  });

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  bool _isBooking = false;

  double get _totalPrice {
    final hours = double.tryParse(widget.hoursController.text) ?? 1.0;
    return widget.service.price * hours;
  }

  Future<void> _handleBooking() async {
    print('DEBUG: _handleBooking called, _isBooking = $_isBooking');
    if (_isBooking) {
      print('DEBUG: Already booking, returning');
      return;
    }
    
    print('DEBUG: Setting _isBooking to true');
    setState(() => _isBooking = true);
    
    try {
      print('DEBUG: Calling widget.onBook()');
      await widget.onBook();
      print('DEBUG: widget.onBook() completed');
    } catch (e) {
      print('DEBUG: Error in _handleBooking: $e');
      // Error is handled in the parent widget
      if (mounted) {
        setState(() => _isBooking = false);
      }
    } finally {
      // Always reset loading state when done
      print('DEBUG: Resetting _isBooking to false in finally block');
      if (mounted) {
        setState(() => _isBooking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Book Service',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // Calendar
            TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 90)),
              focusedDay: widget.selectedDate,
              selectedDayPredicate: (day) => isSameDay(widget.selectedDate, day),
              onDaySelected: (selected, focused) {
                widget.onDateChanged(selected);
              },
              calendarStyle: CalendarStyle(
                selectedDecoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Time Selection
            ListTile(
              leading: const Icon(Icons.access_time, color: AppTheme.primaryColor),
              title: const Text('Time'),
              trailing: TextButton(
                onPressed: widget.onTimeSelect,
                child: Text(
                  widget.selectedTime.format(context),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              tileColor: Colors.grey.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            
            const SizedBox(height: 16),
            
            // Hours
            TextField(
              controller: widget.hoursController,
              decoration: const InputDecoration(
                labelText: 'Number of Hours',
                prefixIcon: Icon(Icons.schedule),
                hintText: 'e.g., 1, 1.5, 2.5',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
              ],
              onChanged: (_) => setState(() {}),
            ),
            
            const SizedBox(height: 16),
            
            // Notes
            TextField(
              controller: widget.notesController,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (Optional)',
                prefixIcon: Icon(Icons.notes),
                hintText: 'Any special requirements...',
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            
            const SizedBox(height: 24),
            
            // Total Price
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Price',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    FormatUtils.formatCurrency(_totalPrice),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Book Button
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isBooking ? null : _handleBooking,
                child: _isBooking
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Confirm Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
