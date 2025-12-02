import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/booking.dart';
import '../shared/submit_review_screen.dart';
import '../shared/active_booking_screen.dart';

/// Client Dashboard Screen - View all bookings
class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    await Provider.of<BookingProvider>(context, listen: false).loadMyBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Pending', icon: Icon(Icons.pending)),
            Tab(text: 'Confirmed', icon: Icon(Icons.check_circle)),
            Tab(text: 'Completed', icon: Icon(Icons.done_all)),
            Tab(text: 'Cancelled', icon: Icon(Icons.cancel)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BookingsList(status: AppConstants.bookingStatusPending),
          _BookingsList(status: AppConstants.bookingStatusConfirmed),
          _BookingsList(status: AppConstants.bookingStatusCompleted),
          _BookingsList(status: AppConstants.bookingStatusCancelled),
        ],
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final String status;

  const _BookingsList({required this.status});

  String get _emptyMessage {
    switch (status) {
      case AppConstants.bookingStatusPending:
        return 'No pending bookings';
      case AppConstants.bookingStatusConfirmed:
        return 'No confirmed bookings';
      case AppConstants.bookingStatusCompleted:
        return 'No completed bookings';
      case AppConstants.bookingStatusCancelled:
        return 'No cancelled bookings';
      default:
        return 'No bookings';
    }
  }

  IconData get _emptyIcon {
    switch (status) {
      case AppConstants.bookingStatusPending:
        return Icons.pending_actions;
      case AppConstants.bookingStatusConfirmed:
        return Icons.event_available;
      case AppConstants.bookingStatusCompleted:
        return Icons.check_circle_outline;
      case AppConstants.bookingStatusCancelled:
        return Icons.cancel_outlined;
      default:
        return Icons.inbox;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final bookings = provider.myBookings
            .where((b) => b.status == status)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Latest first

        if (bookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_emptyIcon, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  _emptyMessage,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadMyBookings(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return _BookingCard(booking: booking)
                  .animate()
                  .fadeIn(delay: (50 * index).ms)
                  .slideX(begin: -0.1, end: 0);
            },
          ),
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;

  const _BookingCard({required this.booking});

  Color _getStatusColor() {
    switch (booking.status) {
      case AppConstants.bookingStatusPending:
        return AppTheme.warningColor;
      case AppConstants.bookingStatusConfirmed:
        return AppTheme.successColor;
      case AppConstants.bookingStatusCompleted:
        return AppTheme.primaryColor;
      case AppConstants.bookingStatusCancelled:
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _getStatusIcon() {
    switch (booking.status) {
      case AppConstants.bookingStatusPending:
        return Icons.pending;
      case AppConstants.bookingStatusConfirmed:
        return Icons.check_circle;
      case AppConstants.bookingStatusCompleted:
        return Icons.done_all;
      case AppConstants.bookingStatusCancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  Future<void> _cancelBooking(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = Provider.of<BookingProvider>(context, listen: false);
    final success = await provider.cancelBooking(booking.id);

    if (context.mounted) {
      if (success) {
        UIUtils.showSuccess(context, 'Booking cancelled');
      } else {
        UIUtils.showError(context, 'Failed to cancel booking');
      }
    }
  }

  void _leaveReview(BuildContext context) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubmitReviewScreen(booking: booking),
      ),
    );
    
    // Refresh bookings if review was submitted
    if (result == true) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser?.id != null) {
        context.read<BookingProvider>().loadUserBookings(authProvider.currentUser!.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final statusIcon = _getStatusIcon();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceTitle ?? 'Service',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        booking.status.toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            
            // Booking Details
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    DateFormatter.formatDateTime(booking.scheduledDate),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Icon(Icons.attach_money, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '₹${booking.totalPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '${booking.hours} hour(s)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      booking.notes!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            
            // Action Buttons
            if (booking.status == AppConstants.bookingStatusPending) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _cancelBooking(context),
                  icon: const Icon(Icons.cancel),
                  label: const Text('Cancel Booking'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                    side: const BorderSide(color: AppTheme.errorColor),
                  ),
                ),
              ),
            ],
            
            if (booking.status == AppConstants.bookingStatusConfirmed) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ActiveBookingScreen(booking: booking),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('View Active Service'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
            
            if (booking.status == AppConstants.bookingStatusCompleted) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _leaveReview(context),
                  icon: const Icon(Icons.star),
                  label: const Text('Leave a Review'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
