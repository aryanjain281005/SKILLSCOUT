import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking.dart';

/// Income Analytics Screen - Track earnings and statistics
class IncomeAnalyticsScreen extends StatefulWidget {
  const IncomeAnalyticsScreen({super.key});

  @override
  State<IncomeAnalyticsScreen> createState() => _IncomeAnalyticsScreenState();
}

class _IncomeAnalyticsScreenState extends State<IncomeAnalyticsScreen> {
  String _selectedPeriod = 'This Month';
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    await bookingProvider.loadProviderBookings(authProvider.currentUser?.id ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Income Analytics'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) => setState(() => _selectedPeriod = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Today', child: Text('Today')),
              const PopupMenuItem(value: 'This Week', child: Text('This Week')),
              const PopupMenuItem(value: 'This Month', child: Text('This Month')),
              const PopupMenuItem(value: 'This Year', child: Text('This Year')),
              const PopupMenuItem(value: 'All Time', child: Text('All Time')),
            ],
          ),
        ],
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final completedBookings = provider.providerBookings
              .where((b) => b.status == AppConstants.bookingStatusCompleted)
              .toList();

          final filteredBookings = _filterBookingsByPeriod(completedBookings);
          final totalEarnings = _calculateEarnings(filteredBookings);
          final platformFee = totalEarnings * 0.10;
          final netEarnings = totalEarnings - platformFee;

          return RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Selector
                  Text(
                    _selectedPeriod,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Earnings Cards
                  _EarningsCard(
                    title: 'Total Earnings',
                    amount: totalEarnings,
                    icon: Icons.account_balance_wallet,
                    color: AppTheme.primaryColor,
                  ).animate().fadeIn(delay: 100.ms).scale(),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _EarningsCard(
                          title: 'Platform Fee (10%)',
                          amount: platformFee,
                          icon: Icons.receipt_long,
                          color: AppTheme.warningColor,
                          compact: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _EarningsCard(
                          title: 'Net Income',
                          amount: netEarnings,
                          icon: Icons.trending_up,
                          color: AppTheme.successColor,
                          compact: true,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Statistics Cards
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Completed',
                          value: filteredBookings.length.toString(),
                          icon: Icons.check_circle,
                          color: AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          title: 'Average/Job',
                          value: filteredBookings.isEmpty 
                              ? '₹0'
                              : FormatUtils.formatCurrency(totalEarnings / filteredBookings.length),
                          icon: Icons.bar_chart,
                          color: AppTheme.accentColor,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 300.ms).scale(),
                  
                  const SizedBox(height: 32),
                  
                  // Transaction History
                  Text(
                    'Transaction History',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  
                  const SizedBox(height: 16),
                  
                  if (filteredBookings.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 32),
                          Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No transactions for this period',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredBookings.map((booking) => _TransactionTile(
                      booking: booking,
                    ).animate().fadeIn(delay: (500 + filteredBookings.indexOf(booking) * 50).ms)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Booking> _filterBookingsByPeriod(List<Booking> bookings) {
    final now = DateTime.now();
    
    return bookings.where((booking) {
      final bookingDate = booking.scheduledTime;
      
      switch (_selectedPeriod) {
        case 'Today':
          return bookingDate.year == now.year &&
                 bookingDate.month == now.month &&
                 bookingDate.day == now.day;
        case 'This Week':
          final weekStart = now.subtract(Duration(days: now.weekday - 1));
          return bookingDate.isAfter(weekStart);
        case 'This Month':
          return bookingDate.year == now.year && bookingDate.month == now.month;
        case 'This Year':
          return bookingDate.year == now.year;
        case 'All Time':
        default:
          return true;
      }
    }).toList();
  }

  double _calculateEarnings(List<Booking> bookings) {
    return bookings.fold<double>(0, (sum, booking) => sum + booking.totalPrice);
  }
}

class _EarningsCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final bool compact;

  const _EarningsCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: compact ? 24 : 32),
              const Spacer(),
              if (!compact)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '90%',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: compact ? 8 : 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: compact ? 12 : 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            FormatUtils.formatCurrency(amount),
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 20 : 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Booking booking;

  const _TransactionTile({required this.booking});

  @override
  Widget build(BuildContext context) {
    final earnings = booking.totalPrice * 0.9;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_circle,
              color: AppTheme.successColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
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
                const SizedBox(height: 4),
                Text(
                  DateFormatter.formatDate(booking.scheduledDate),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                FormatUtils.formatCurrency(earnings),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${booking.hours}h',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
