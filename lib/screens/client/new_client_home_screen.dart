import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animations/animations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/skillscout_logo.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking.dart';
import '../shared/search_screen.dart';
import '../shared/service_detail_screen.dart';
import '../shared/active_booking_screen.dart';
import '../shared/leaderboard_screen.dart';
import 'client_dashboard_screen.dart';
import 'client_profile_screen.dart';
import 'ai_provider_recommendation_screen.dart';

/// Modern Client Home Screen with Stats and Quick Actions
class NewClientHomeScreen extends StatefulWidget {
  const NewClientHomeScreen({super.key});

  @override
  State<NewClientHomeScreen> createState() => _NewClientHomeScreenState();
}

class _NewClientHomeScreenState extends State<NewClientHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id ?? '';
      
      Provider.of<ServiceProvider>(context, listen: false).loadServices();
      Provider.of<BookingProvider>(context, listen: false).loadUserBookings(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final serviceProvider = Provider.of<ServiceProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Softer background
      body: RefreshIndicator(
        onRefresh: () async {
          final userId = authProvider.currentUser?.id ?? '';
          await serviceProvider.loadServices();
          await bookingProvider.loadUserBookings(userId);
        },
        child: CustomScrollView(
          slivers: [
            // Modern App Bar
            _buildAppBar(context, authProvider),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    
                    // Stats Cards
                    _buildStatsSection(bookingProvider),
                    
                    const SizedBox(height: 32),
                    
                    // Quick Actions
                    _buildQuickActions(context),
                    
                    const SizedBox(height: 32),
                    
                    // Active Bookings
                    _buildActiveBookings(bookingProvider),
                    
                    const SizedBox(height: 32),
                    
                    // Categories
                    _buildCategories(context, serviceProvider),
                    
                    const SizedBox(height: 32),
                    
                    // Popular Services
                    _buildPopularServices(context, serviceProvider),
                    
                    const SizedBox(height: 100), // Bottom padding
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AuthProvider authProvider) {
    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),
            // Decorative circles
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const SkillScoutLogo(
                          size: 42,
                          animate: true,
                          showText: false,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'SKILLSCOUT',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                'Find • Book • Excel',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.85),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildIconButton(
                          icon: Icons.leaderboard_outlined,
                          onTap: () => Navigator.of(context).push(
                            SlideUpPageRoute(page: const LeaderboardScreen()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildIconButton(
                          icon: Icons.search,
                          onTap: () => Navigator.of(context).push(
                            FadeScalePageRoute(page: const SearchScreen()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildIconButton(
                          icon: Icons.person_outline,
                          onTap: () => Navigator.of(context).push(
                            SlideUpPageRoute(page: const ClientProfileScreen()),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      FormatUtils.getGreeting(),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ).animate().fadeIn().slideX(begin: -0.2),
                    const SizedBox(height: 4),
                    Text(
                      authProvider.currentUser?.name ?? 'User',
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({required IconData icon, required VoidCallback onTap}) {
    return GlassContainer(
      blur: 5,
      opacity: 0.2,
      padding: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildStatsSection(BookingProvider bookingProvider) {
    final activeBookings = bookingProvider.myBookings
        .where((b) => b.status == AppConstants.bookingStatusPending ||
                     b.status == AppConstants.bookingStatusConfirmed)
        .length;
    
    final completedBookings = bookingProvider.myBookings
        .where((b) => b.status == AppConstants.bookingStatusCompleted)
        .length;
    
    final totalSpent = bookingProvider.myBookings
        .where((b) => b.status == AppConstants.bookingStatusCompleted)
        .fold<double>(0.0, (sum, b) => sum + (b.totalPrice ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn().slideX(),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Active',
                value: activeBookings.toString(),
                icon: Icons.pending_actions_outlined,
                color: AppTheme.warningColor,
                delay: 100,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCard(
                title: 'Completed',
                value: completedBookings.toString(),
                icon: Icons.check_circle_outline,
                color: AppTheme.successColor,
                delay: 200,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCard(
                title: 'Spent',
                value: FormatUtils.formatCurrency(totalSpent),
                icon: Icons.account_balance_wallet_outlined,
                color: AppTheme.accentColor,
                isCompact: true,
                delay: 300,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 200.ms).slideX(),
        const SizedBox(height: 16),
        // AI Provider Finder Banner
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              FadeScalePageRoute(page: const AIProviderRecommendationScreen()),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4158D0), Color(0xFFC850C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4158D0).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.psychology,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Provider Finder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Describe your problem, get smart recommendations!',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 300.ms).scale(curve: Curves.easeOutBack),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: 'My Bookings',
                subtitle: 'View history',
                icon: Icons.calendar_today_outlined,
                color: AppTheme.primaryColor,
                onTap: () {
                  Navigator.of(context).push(
                    SlideUpPageRoute(page: const ClientDashboardScreen()),
                  );
                },
                delay: 400,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ActionCard(
                title: 'Search',
                subtitle: 'Find services',
                icon: Icons.search,
                color: AppTheme.accentColor,
                onTap: () {
                  Navigator.of(context).push(
                    FadeScalePageRoute(page: const SearchScreen()),
                  );
                },
                delay: 500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategories(BuildContext context, ServiceProvider serviceProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 400.ms).slideX(),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: AppConstants.serviceCategories.length,
            itemBuilder: (context, index) {
              final category = AppConstants.serviceCategories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _CategoryCard(
                  category: category,
                  onTap: () {
                    serviceProvider.loadServicesByCategory(category);
                  },
                  index: index,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularServices(BuildContext context, ServiceProvider serviceProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Popular Services',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  FadeScalePageRoute(page: const SearchScreen()),
                );
              },
              child: const Text('See All'),
            ),
          ],
        ).animate().fadeIn(delay: 600.ms).slideX(),
        const SizedBox(height: 16),
        if (serviceProvider.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (serviceProvider.error != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(serviceProvider.error!),
            ),
          )
        else if (serviceProvider.services.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No services available'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: serviceProvider.services.take(5).length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final service = serviceProvider.services[index];
              return _ServiceCard(
                service: service,
                onTap: () {
                  Navigator.of(context).push(
                    FadeScalePageRoute(
                      page: ServiceDetailScreen(serviceId: service.id),
                    ),
                  );
                },
                index: index,
              );
            },
          ),
      ],
    );
  }

  Widget _buildActiveBookings(BookingProvider bookingProvider) {
    final activeBookings = bookingProvider.myBookings
        .where((b) => b.status == AppConstants.bookingStatusPending ||
                     b.status == AppConstants.bookingStatusConfirmed)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (activeBookings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Bookings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${activeBookings.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ).animate().fadeIn(delay: 300.ms).slideX(),
        const SizedBox(height: 16),
        ...activeBookings.map((booking) {
          final index = activeBookings.indexOf(booking);
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ActiveBookingCard(booking: booking, index: index),
          );
        }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isCompact;
  final int delay;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isCompact = false,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: isCompact ? 16 : 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.2, end: 0);
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int delay;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: delay.ms).scale();
  }
}

class _CategoryCard extends StatelessWidget {
  final String category;
  final VoidCallback onTap;
  final int index;

  const _CategoryCard({
    required this.category,
    required this.onTap,
    required this.index,
  });

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'cleaning': return Icons.cleaning_services_outlined;
      case 'plumbing': return Icons.plumbing_outlined;
      case 'electrical': return Icons.electrical_services_outlined;
      case 'carpentry': return Icons.carpenter_outlined;
      case 'painting': return Icons.format_paint_outlined;
      case 'gardening': return Icons.yard_outlined;
      case 'tutoring': return Icons.school_outlined;
      case 'beauty': return Icons.face_outlined;
      case 'fitness': return Icons.fitness_center_outlined;
      case 'photography': return Icons.camera_alt_outlined;
      default: return Icons.home_repair_service_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getCategoryIcon(category),
                size: 32,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              category,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (50 * index + 500).ms).slideX(begin: 0.2, end: 0);
  }
}

class _ServiceCard extends StatelessWidget {
  final dynamic service;
  final VoidCallback onTap;
  final int index;

  const _ServiceCard({
    required this.service,
    required this.onTap,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Service Image
                Hero(
                  tag: 'service_image_${service.id}',
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              service.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                size: 30,
                                color: AppTheme.textLight,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.home_repair_service_outlined,
                            size: 30,
                            color: AppTheme.primaryColor,
                          ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Service Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              service.providerName ?? 'Provider',
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  '${service.rating.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            FormatUtils.formatCurrency(service.price),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (50 * index + 700).ms).slideY(begin: 0.2, end: 0);
  }
}

class _ActiveBookingCard extends StatelessWidget {
  final Booking booking;
  final int index;

  const _ActiveBookingCard({
    required this.booking,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isConfirmed = booking.status == AppConstants.bookingStatusConfirmed;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isConfirmed ? AppTheme.successColor : AppTheme.warningColor).withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: (isConfirmed ? AppTheme.successColor : AppTheme.warningColor).withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isConfirmed ? AppTheme.successColor : AppTheme.warningColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isConfirmed ? Icons.check_circle_outline : Icons.pending_outlined,
                    color: isConfirmed ? AppTheme.successColor : AppTheme.warningColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceName ?? 'Service',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isConfirmed ? 'Confirmed' : 'Pending Confirmation',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isConfirmed ? AppTheme.successColor : AppTheme.warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1),
            ),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      DateFormatter.formatDateTime(booking.scheduledDate),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Text(
                  FormatUtils.formatCurrency(booking.totalPrice),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            if (isConfirmed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ActiveBookingScreen(booking: booking),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('View Active Service'),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningColor.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.warningColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Waiting for provider',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.warningColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (400 + index * 100).ms).slideX(begin: 0.1, end: 0);
  }
}
