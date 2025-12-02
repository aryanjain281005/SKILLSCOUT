import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';

/// Enhanced Income Analytics Screen with Charts
class EnhancedIncomeAnalyticsScreen extends StatefulWidget {
  const EnhancedIncomeAnalyticsScreen({super.key});

  @override
  State<EnhancedIncomeAnalyticsScreen> createState() => _EnhancedIncomeAnalyticsScreenState();
}

class _EnhancedIncomeAnalyticsScreenState extends State<EnhancedIncomeAnalyticsScreen> {
  String _selectedPeriod = 'Month';
  final List<String> _periods = ['Today', 'Week', 'Month', 'Year', 'All Time'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final providerId = authProvider.currentUser?.id ?? '';
      Provider.of<BookingProvider>(context, listen: false).loadProviderBookings(providerId);
    });
  }

  List<dynamic> _getFilteredBookings(BookingProvider provider) {
    final now = DateTime.now();
    final completedBookings = provider.providerBookings
        .where((b) => b.status == AppConstants.bookingStatusCompleted)
        .toList();

    switch (_selectedPeriod) {
      case 'Today':
        return completedBookings.where((b) => 
          b.scheduledTime != null &&
          b.scheduledTime!.year == now.year &&
          b.scheduledTime!.month == now.month &&
          b.scheduledTime!.day == now.day
        ).toList();
      case 'Week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return completedBookings.where((b) => 
          b.scheduledTime != null && b.scheduledTime!.isAfter(weekAgo)
        ).toList();
      case 'Month':
        return completedBookings.where((b) => 
          b.scheduledTime != null &&
          b.scheduledTime!.year == now.year &&
          b.scheduledTime!.month == now.month
        ).toList();
      case 'Year':
        return completedBookings.where((b) => 
          b.scheduledTime != null && b.scheduledTime!.year == now.year
        ).toList();
      default:
        return completedBookings;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          final filteredBookings = _getFilteredBookings(provider);
          final totalEarnings = filteredBookings.fold<double>(
            0.0,
            (sum, b) => sum + (b.totalPrice ?? 0),
          );
          final platformFee = totalEarnings * 0.15;
          final netIncome = totalEarnings - platformFee;

          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Income Analytics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Period Filter
                    _buildPeriodFilter(),
                    
                    const SizedBox(height: 20),
                    
                    // Earnings Summary Cards
                    _buildEarningsSummary(totalEarnings, platformFee, netIncome),
                    
                    const SizedBox(height: 24),
                    
                    // Earnings Chart
                    _buildEarningsChart(filteredBookings),
                    
                    const SizedBox(height: 24),
                    
                    // Stats Grid
                    _buildStatsGrid(filteredBookings, totalEarnings),
                    
                    const SizedBox(height: 24),
                    
                    // Category Breakdown
                    _buildCategoryBreakdown(filteredBookings),
                    
                    const SizedBox(height: 24),
                    
                    // Recent Transactions
                    _buildTransactionsList(filteredBookings),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: _periods.map((period) {
          final isSelected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = period),
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    period,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildEarningsSummary(double totalEarnings, double platformFee, double netIncome) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _EarningsCard(
            title: 'Total Earnings',
            amount: totalEarnings,
            icon: Icons.account_balance_wallet,
            color: AppTheme.successColor,
            isLarge: true,
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _EarningsCard(
                  title: 'Platform Fee (15%)',
                  amount: platformFee,
                  icon: Icons.receipt_long,
                  color: AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EarningsCard(
                  title: 'Net Income',
                  amount: netIncome,
                  icon: Icons.monetization_on,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildEarningsChart(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const SizedBox.shrink();
    }

    // Prepare chart data based on period
    final chartData = _prepareChartData(bookings);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'Earnings Trend',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 && value.toInt() < chartData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              chartData[value.toInt()]['label'],
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '₹${value.toInt()}',
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      chartData.length,
                      (i) => FlSpot(i.toDouble(), chartData[i]['value'].toDouble()),
                    ),
                    isCurved: true,
                    gradient: AppTheme.primaryGradient,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppTheme.primaryColor,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor.withOpacity(0.3),
                          AppTheme.primaryColor.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0);
  }

  List<Map<String, dynamic>> _prepareChartData(List<dynamic> bookings) {
    if (_selectedPeriod == 'Week') {
      // Last 7 days
      final data = <Map<String, dynamic>>[];
      for (int i = 6; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dayBookings = bookings.where((b) =>
          b.scheduledTime != null &&
          b.scheduledTime!.year == date.year &&
          b.scheduledTime!.month == date.month &&
          b.scheduledTime!.day == date.day
        );
        final total = dayBookings.fold<double>(0.0, (sum, b) => sum + (b.totalPrice ?? 0));
        data.add({
          'label': ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][date.weekday % 7],
          'value': total,
        });
      }
      return data;
    } else if (_selectedPeriod == 'Month') {
      // Last 4 weeks
      final data = <Map<String, dynamic>>[];
      for (int i = 3; i >= 0; i--) {
        final weekStart = DateTime.now().subtract(Duration(days: i * 7 + 7));
        final weekEnd = weekStart.add(const Duration(days: 7));
        final weekBookings = bookings.where((b) =>
          b.scheduledTime != null &&
          b.scheduledTime!.isAfter(weekStart) &&
          b.scheduledTime!.isBefore(weekEnd)
        );
        final total = weekBookings.fold<double>(0.0, (sum, b) => sum + (b.totalPrice ?? 0));
        data.add({
          'label': 'W${4 - i}',
          'value': total,
        });
      }
      return data;
    } else if (_selectedPeriod == 'Year') {
      // Last 12 months
      final data = <Map<String, dynamic>>[];
      for (int i = 11; i >= 0; i--) {
        final month = DateTime(DateTime.now().year, DateTime.now().month - i);
        final monthBookings = bookings.where((b) =>
          b.scheduledTime != null &&
          b.scheduledTime!.year == month.year &&
          b.scheduledTime!.month == month.month
        );
        final total = monthBookings.fold<double>(0.0, (sum, b) => sum + (b.totalPrice ?? 0));
        data.add({
          'label': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month.month - 1],
          'value': total,
        });
      }
      return data;
    } else {
      // Default: show available data points
      return bookings.take(7).map((b) => {
        'label': b.scheduledTime != null ? '${b.scheduledTime!.day}/${b.scheduledTime!.month}' : 'N/A',
        'value': b.totalPrice ?? 0,
      }).toList();
    }
  }

  Widget _buildStatsGrid(List<dynamic> bookings, double totalEarnings) {
    final avgPerJob = bookings.isEmpty ? 0.0 : totalEarnings / bookings.length;
    final highestEarning = bookings.isEmpty ? 0.0 : bookings.map((b) => b.totalPrice ?? 0).reduce((a, b) => a > b ? a : b);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistics',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Jobs Completed',
                  value: bookings.length.toString(),
                  icon: Icons.check_circle,
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Avg per Job',
                  value: FormatUtils.formatCurrency(avgPerJob),
                  icon: Icons.trending_up,
                  color: AppTheme.accentColor,
                  isCompact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Highest Earning',
                  value: FormatUtils.formatCurrency(highestEarning),
                  icon: Icons.star,
                  color: Colors.amber,
                  isCompact: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Growth',
                  value: '+12%',
                  icon: Icons.arrow_upward,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildCategoryBreakdown(List<dynamic> bookings) {
    if (bookings.isEmpty) return const SizedBox.shrink();

    final categoryEarnings = <String, double>{};
    for (final booking in bookings) {
      final category = booking.serviceTitle ?? 'Other';
      categoryEarnings[category] = (categoryEarnings[category] ?? 0) + (booking.totalPrice ?? 0);
    }

    final sortedCategories = categoryEarnings.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pie_chart, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'Top Services',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...sortedCategories.take(5).map((entry) {
            final percentage = (entry.value / bookings.fold<double>(0.0, (sum, b) => sum + (b.totalPrice ?? 0))) * 100;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        FormatUtils.formatCurrency(entry.value),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildTransactionsList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'No transactions in this period',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Transactions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...bookings.take(10).map((booking) => _TransactionTile(booking: booking)),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0);
  }
}

class _EarningsCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final bool isLarge;

  const _EarningsCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isLarge ? 24 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white, size: isLarge ? 32 : 24),
              if (isLarge)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+15%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: isLarge ? 16 : 12),
          Text(
            FormatUtils.formatCurrency(amount),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isLarge ? 32 : 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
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
  final bool isCompact;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: isCompact ? 16 : 20,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final dynamic booking;

  const _TransactionTile({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.successColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.arrow_downward,
            color: AppTheme.successColor,
            size: 20,
          ),
        ),
        title: Text(
          booking.serviceTitle ?? 'Service',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          booking.scheduledTime != null
              ? FormatUtils.formatDate(booking.scheduledTime!)
              : 'Date not available',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        trailing: Text(
          FormatUtils.formatCurrency(booking.totalPrice ?? 0),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.successColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
