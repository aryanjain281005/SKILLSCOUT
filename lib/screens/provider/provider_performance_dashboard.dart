import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking.dart';

class ProviderPerformanceDashboard extends StatefulWidget {
  const ProviderPerformanceDashboard({super.key});

  @override
  State<ProviderPerformanceDashboard> createState() => _ProviderPerformanceDashboardState();
}

class _ProviderPerformanceDashboardState extends State<ProviderPerformanceDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'Month';
  final List<String> _periods = ['Week', 'Month', 'Quarter', 'Year'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        bookingProvider.loadProviderBookings(authProvider.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Booking> _getFilteredBookings(List<Booking> bookings) {
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case 'Week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'Quarter':
        startDate = DateTime(now.year, now.month - 3, now.day);
        break;
      case 'Year':
        startDate = DateTime(now.year - 1, now.month, now.day);
        break;
      case 'Month':
      default:
        startDate = DateTime(now.year, now.month - 1, now.day);
        break;
    }

    return bookings.where((booking) {
      return booking.createdAt.isAfter(startDate);
    }).toList();
  }

  Map<String, dynamic> _calculatePerformanceMetrics(List<Booking> bookings) {
    if (bookings.isEmpty) {
      return {
        'completionRate': 0.0,
        'avgRating': 0.0,
        'responseTime': '0h',
        'revenueGrowth': 0.0,
        'totalServices': 0,
        'repeatRate': 0.0,
        'avgServiceValue': 0.0,
        'performanceScore': 0.0,
      };
    }

    final completedBookings = bookings.where((b) => b.status == 'completed').length;
    final completionRate = (completedBookings / bookings.length) * 100;
    
    // Mock rating calculation (you'll get this from reviews table)
    final avgRating = 4.2 + (completionRate / 100) * 0.8;
    
    final totalRevenue = bookings.fold<double>(0, (sum, b) => sum + (b.totalPrice ?? 0.0));
    final avgServiceValue = totalRevenue / bookings.length;
    
    // Calculate repeat customers (mock for now)
    final repeatRate = (completedBookings > 5 ? 35.0 : 15.0);
    
    // Performance score algorithm
    final performanceScore = (
      (completionRate * 0.25) +
      (avgRating * 20 * 0.25) +
      (repeatRate * 0.20) +
      (avgServiceValue / 50 * 0.15) +
      (completedBookings > 10 ? 15 : completedBookings * 1.5)
    );

    return {
      'completionRate': completionRate,
      'avgRating': avgRating,
      'responseTime': '2.4h',
      'revenueGrowth': 23.5,
      'totalServices': bookings.length,
      'repeatRate': repeatRate,
      'avgServiceValue': avgServiceValue,
      'performanceScore': performanceScore.clamp(0, 100),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, child) {
          final allBookings = bookingProvider.providerBookings;
          final filteredBookings = _getFilteredBookings(allBookings);
          final metrics = _calculatePerformanceMetrics(filteredBookings);

          return CustomScrollView(
            slivers: [
              _buildAppBar(context, metrics),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildPeriodFilter(),
                    _buildPerformanceScore(metrics),
                    _buildKPICards(metrics),
                    _buildTabSection(),
                    _buildTabContent(metrics, filteredBookings),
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

  Widget _buildAppBar(BuildContext context, Map<String, dynamic> metrics) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Performance Intelligence',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.3, end: 0),
                  const SizedBox(height: 6),
                  Text(
                    'Track, analyze, and improve your professional metrics',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: -0.3, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _periods.length,
        itemBuilder: (context, index) {
          final period = _periods[index];
          final isSelected = period == _selectedPeriod;
          
          return GestureDetector(
            onTap: () => setState(() => _selectedPeriod = period),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.primaryGradient : null,
                color: isSelected ? null : Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ] : null,
              ),
              child: Center(
                child: Text(
                  period,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ).animate(key: ValueKey('$period-$isSelected'))
            .scale(duration: 300.ms, curve: Curves.easeOutCubic);
        },
      ),
    );
  }

  Widget _buildPerformanceScore(Map<String, dynamic> metrics) {
    final score = metrics['performanceScore'] as double;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.1),
            AppTheme.secondaryColor.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Overall Performance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getPerformanceLevel(score),
                      style: TextStyle(
                        fontSize: 13,
                        color: _getPerformanceColor(score),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getPerformanceColor(score).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${score.toStringAsFixed(1)}/100',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getPerformanceColor(score),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              tween: Tween(begin: 0.0, end: score / 100),
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation(
                    _getPerformanceColor(score),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildScoreLabel('0', Colors.grey[400]!),
              _buildScoreLabel('50', Colors.orange[400]!),
              _buildScoreLabel('100', Colors.green[400]!),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale(delay: 100.ms, duration: 500.ms);
  }

  Widget _buildScoreLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _getPerformanceLevel(double score) {
    if (score >= 90) return 'Exceptional • Top 5%';
    if (score >= 75) return 'Excellent • Top 15%';
    if (score >= 60) return 'Good • Above Average';
    if (score >= 40) return 'Average • Keep Improving';
    return 'Needs Improvement';
  }

  Color _getPerformanceColor(double score) {
    if (score >= 90) return const Color(0xFF00C853);
    if (score >= 75) return const Color(0xFF64DD17);
    if (score >= 60) return const Color(0xFFFFC107);
    if (score >= 40) return const Color(0xFFFF9800);
    return const Color(0xFFE53935);
  }

  Widget _buildKPICards(Map<String, dynamic> metrics) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Completion Rate',
                  '${metrics['completionRate'].toStringAsFixed(1)}%',
                  Icons.check_circle_outline,
                  const Color(0xFF00C853),
                  metrics['completionRate'] > 80 ? '↗' : '↘',
                  0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Avg Rating',
                  metrics['avgRating'].toStringAsFixed(1),
                  Icons.star_outline,
                  const Color(0xFFFFC107),
                  '↗',
                  100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Response Time',
                  metrics['responseTime'],
                  Icons.access_time_outlined,
                  const Color(0xFF2196F3),
                  '↗',
                  200,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Revenue Growth',
                  '+${metrics['revenueGrowth'].toStringAsFixed(1)}%',
                  Icons.trending_up,
                  const Color(0xFF9C27B0),
                  '↗',
                  300,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKPICard(String title, String value, IconData icon, Color color, String trend, int delay) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(
                trend,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: trend == '↗' ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(delay: delay.ms, duration: 500.ms)
      .slideY(begin: 0.3, end: 0, delay: delay.ms, duration: 500.ms);
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey[600],
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        tabs: const [
          Tab(text: 'Benchmarking'),
          Tab(text: 'Insights'),
          Tab(text: 'Trends'),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms);
  }

  Widget _buildTabContent(Map<String, dynamic> metrics, List<Booking> bookings) {
    return Container(
      height: 400,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildBenchmarkingTab(metrics),
          _buildInsightsTab(metrics, bookings),
          _buildTrendsTab(bookings),
        ],
      ),
    );
  }

  Widget _buildBenchmarkingTab(Map<String, dynamic> metrics) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildBenchmarkCard(
            'Completion Rate',
            metrics['completionRate'],
            75.0, // Category average
            92.0, // Top 10%
            Icons.check_circle_outline,
            const Color(0xFF00C853),
          ),
          const SizedBox(height: 12),
          _buildBenchmarkCard(
            'Average Rating',
            (metrics['avgRating'] as double) * 20,
            68.0,
            88.0,
            Icons.star_outline,
            const Color(0xFFFFC107),
          ),
          const SizedBox(height: 12),
          _buildBenchmarkCard(
            'Repeat Customer Rate',
            metrics['repeatRate'],
            25.0,
            45.0,
            Icons.repeat,
            const Color(0xFF2196F3),
          ),
        ],
      ),
    );
  }

  Widget _buildBenchmarkCard(String title, double yourValue, double avgValue, double top10Value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildBenchmarkBar('You', yourValue, color, true),
          const SizedBox(height: 12),
          _buildBenchmarkBar('Category Avg', avgValue, Colors.grey[400]!, false),
          const SizedBox(height: 12),
          _buildBenchmarkBar('Top 10%', top10Value, Colors.green[400]!, false),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).scale(delay: 100.ms);
  }

  Widget _buildBenchmarkBar(String label, double value, Color color, bool highlight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
                color: highlight ? Colors.black87 : Colors.grey[600],
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: value / 100),
            builder: (context, animValue, child) {
              return LinearProgressIndicator(
                value: animValue,
                minHeight: highlight ? 10 : 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(color),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsTab(Map<String, dynamic> metrics, List<Booking> bookings) {
    // Calculate client loyalty metrics
    final clientBookings = <String, int>{};
    for (var booking in bookings) {
      final clientId = booking.userId;
      if (clientId.isNotEmpty) {
        clientBookings[clientId] = (clientBookings[clientId] ?? 0) + 1;
      }
    }
    final repeatClients = clientBookings.values.where((count) => count > 1).length;
    final totalClients = clientBookings.length;
    final repeatRate = totalClients > 0 ? (repeatClients / totalClients * 100) : 0.0;
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Client Loyalty Card
          _buildClientLoyaltyCard(
            repeatClients: repeatClients,
            totalClients: totalClients,
            repeatRate: repeatRate,
          ),
          const SizedBox(height: 12),
          _buildInsightCard(
            'AI Recommendation',
            'Your completion rate is ${metrics['completionRate'].toStringAsFixed(0)}%, which is ${metrics['completionRate'] > 75 ? 'above' : 'below'} average. ${metrics['completionRate'] > 75 ? 'Keep up the excellent work!' : 'Focus on completing booked services to improve your ranking.'}',
            Icons.lightbulb_outline,
            const Color(0xFFFFC107),
            0,
          ),
          const SizedBox(height: 12),
          _buildInsightCard(
            'Growth Opportunity',
            'Services in the evening (6-9 PM) have 40% higher acceptance rates. Consider adjusting your availability.',
            Icons.trending_up,
            const Color(0xFF00C853),
            100,
          ),
          const SizedBox(height: 12),
          _buildInsightCard(
            'Risk Alert',
            bookings.length < 5 ? 'Low booking volume detected. Update your profile and add more service categories to increase visibility.' : 'No issues detected. You\'re performing well!',
            Icons.warning_amber_outlined,
            bookings.length < 5 ? const Color(0xFFFF9800) : const Color(0xFF2196F3),
            200,
          ),
        ],
      ),
    );
  }

  Widget _buildClientLoyaltyCard({
    required int repeatClients,
    required int totalClients,
    required double repeatRate,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF9C27B0).withOpacity(0.1),
            const Color(0xFF9C27B0).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9C27B0).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Color(0xFF9C27B0),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Client Loyalty',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Relationship management',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${repeatRate.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9C27B0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildLoyaltyStat(
                  'Repeat Clients',
                  '$repeatClients',
                  Icons.people,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLoyaltyStat(
                  'Total Clients',
                  '$totalClients',
                  Icons.person_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  repeatRate > 30 ? Icons.check_circle : Icons.info_outline,
                  size: 16,
                  color: repeatRate > 30 ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    repeatRate > 30
                        ? 'Excellent! ${repeatClients} clients trust you for repeat services'
                        : 'Focus on quality service to increase repeat bookings',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[700],
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildLoyaltyStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF9C27B0), size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String title, String description, IconData icon, Color color, int delay) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(delay: delay.ms, duration: 500.ms)
      .slideX(begin: 0.2, end: 0, delay: delay.ms);
  }

  Widget _buildTrendsTab(List<Booking> bookings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue Trend',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: bookings.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.show_chart, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'No data available yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 500,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey[200],
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '₹${(value / 1000).toStringAsFixed(0)}k',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 11,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                            if (value.toInt() >= 0 && value.toInt() < months.length) {
                              return Text(
                                months[value.toInt()],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 11,
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(6, (index) {
                          return FlSpot(index.toDouble(), 1000 + (index * 300) + (bookings.length * 50).toDouble());
                        }),
                        isCurved: true,
                        gradient: AppTheme.primaryGradient,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color: Colors.white,
                              strokeWidth: 2,
                              strokeColor: AppTheme.primaryColor,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor.withOpacity(0.2),
                              AppTheme.primaryColor.withOpacity(0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 800.ms),
          ),
        ],
      ),
    );
  }
}
