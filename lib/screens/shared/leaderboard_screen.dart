import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _confettiController;
  late AnimationController _pulseController;
  String _selectedPeriod = 'Week';
  final List<String> _periods = ['Week', 'Month', 'All Time'];
  String _selectedCategory = 'All Categories';
  final List<String> _categories = [
    'All Categories',
    'Plumbing',
    'Electrical',
    'Cleaning',
    'Carpentry',
    'Painting',
    'Other',
  ];
  
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
    
    // Trigger confetti on first load
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _confettiController.forward();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _confettiController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildTop3Podium(),
                    _buildFilters(),
                    _buildTabSection(),
                    _buildTabContent(),
                  ],
                ),
              ),
            ],
          ),
          // Floating confetti overlay
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _confettiController,
              builder: (context, child) {
                return CustomPaint(
                  size: MediaQuery.of(context).size,
                  painter: _ConfettiPainter(
                    progress: _confettiController.value,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    // Parallax effect based on scroll
    final parallaxOffset = _scrollOffset * 0.5;
    
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          children: [
            // Animated gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B1538), Color(0xFFCE1E3C), Color(0xFFE23744)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .shimmer(duration: 4.seconds, color: Colors.white.withOpacity(0.1)),
            
            // Floating decorative elements with parallax
            Positioned(
              top: -60 + parallaxOffset * 0.3,
              right: -40,
              child: _buildFloatingCircle(180, 0.08),
            ),
            Positioned(
              top: 40 - parallaxOffset * 0.2,
              left: -30,
              child: _buildFloatingCircle(120, 0.06),
            ),
            Positioned(
              bottom: 20 + parallaxOffset * 0.1,
              right: 40,
              child: _buildFloatingCircle(80, 0.05),
            ),
            
            // Trophy icon with glow
            Positioned(
              top: 80,
              right: 20,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.3 + _pulseController.value * 0.2),
                          blurRadius: 20 + _pulseController.value * 10,
                          spreadRadius: 5 + _pulseController.value * 5,
                        ),
                      ],
                    ),
                    child: const Text('🏆', style: TextStyle(fontSize: 40)),
                  );
                },
              ),
            ).animate().scale(delay: 300.ms, curve: Curves.elasticOut),
            
            // Header content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.leaderboard,
                            color: Colors.white,
                            size: 28,
                          ),
                        ).animate().scale(delay: 100.ms, curve: Curves.elasticOut),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Leaderboard',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.location_on, color: Colors.white70, size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'Top performers in your area',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFloatingCircle(double size, double opacity) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + _pulseController.value * 0.1,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(opacity),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildTop3Podium() {
    return Consumer2<BookingProvider, ServiceProvider>(
      builder: (context, bookingProvider, serviceProvider, child) {
        final leaderboard = _generateMockLeaderboard(bookingProvider, serviceProvider);
        if (leaderboard.length < 3) return const SizedBox.shrink();
        
        final top3 = leaderboard.take(3).toList();
        
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2nd Place
              _buildPodiumItem(
                rank: 2,
                data: top3[1],
                height: 100,
                delay: 300,
              ),
              const SizedBox(width: 8),
              // 1st Place
              _buildPodiumItem(
                rank: 1,
                data: top3[0],
                height: 130,
                delay: 100,
              ),
              const SizedBox(width: 8),
              // 3rd Place
              _buildPodiumItem(
                rank: 3,
                data: top3[2],
                height: 80,
                delay: 500,
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildPodiumItem({
    required int rank,
    required Map<String, dynamic> data,
    required double height,
    required int delay,
  }) {
    final colors = [
      [const Color(0xFFFFD700), const Color(0xFFFFA500)], // Gold
      [const Color(0xFFC0C0C0), const Color(0xFF808080)], // Silver
      [const Color(0xFFCD7F32), const Color(0xFF8B4513)], // Bronze
    ];
    
    final medalEmoji = ['🥇', '🥈', '🥉'];
    final gradient = LinearGradient(
      colors: colors[rank - 1],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar with crown for #1
          Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              if (rank == 1)
                Positioned(
                  top: -20,
                  child: const Text('👑', style: TextStyle(fontSize: 24))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: 0, end: -5, duration: 1.seconds),
                ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: gradient,
                  boxShadow: [
                    BoxShadow(
                      color: colors[rank - 1][0].withOpacity(0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: rank == 1 ? 36 : 28,
                  backgroundColor: Colors.white,
                  child: Text(
                    (data['name'] as String).substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: rank == 1 ? 24 : 18,
                      fontWeight: FontWeight.bold,
                      color: colors[rank - 1][0],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Name
          Text(
            (data['name'] as String).split(' ').first,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Score
          Text(
            '${data['score']} pts',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          // Podium
          Container(
            height: height,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              boxShadow: [
                BoxShadow(
                  color: colors[rank - 1][0].withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                medalEmoji[rank - 1],
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
        ],
      ).animate()
        .fadeIn(delay: delay.ms)
        .slideY(begin: 0.3, delay: delay.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period filter
          Container(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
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
                  .scale(duration: 300.ms);
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Category filter
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: InputDecoration(
              labelText: 'Filter by Category',
              prefixIcon: const Icon(Icons.filter_list),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: _categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedCategory = value);
              }
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        tabs: const [
          Tab(text: 'Top Providers'),
          Tab(text: 'Rising Stars'),
          Tab(text: 'Categories'),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildTabContent() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      padding: const EdgeInsets.all(16),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildTopProvidersTab(),
          _buildRisingStarsTab(),
          _buildCategoriesTab(),
        ],
      ),
    );
  }

  Widget _buildTopProvidersTab() {
    return Consumer2<BookingProvider, ServiceProvider>(
      builder: (context, bookingProvider, serviceProvider, child) {
        // Mock leaderboard data - in production, fetch from backend
        final leaderboard = _generateMockLeaderboard(bookingProvider, serviceProvider);
        
        if (leaderboard.isEmpty) {
          return _buildEmptyState('No providers found', Icons.people_outline);
        }
        
        return ListView.builder(
          itemCount: leaderboard.length,
          itemBuilder: (context, index) {
            final provider = leaderboard[index];
            final rank = index + 1;
            
            return _buildLeaderboardCard(
              rank: rank,
              providerName: provider['name'] as String,
              category: provider['category'] as String,
              score: provider['score'] as int,
              completedServices: provider['completed'] as int,
              rating: provider['rating'] as double,
              tier: provider['tier'] as String,
              isCurrentUser: provider['isCurrentUser'] as bool,
              delay: index * 50,
            );
          },
        );
      },
    );
  }

  Widget _buildRisingStarsTab() {
    return Consumer2<BookingProvider, ServiceProvider>(
      builder: (context, bookingProvider, serviceProvider, child) {
        final risingStars = _generateRisingStarsData(bookingProvider, serviceProvider);
        
        if (risingStars.isEmpty) {
          return _buildEmptyState('No rising stars yet', Icons.trending_up);
        }
        
        return ListView.builder(
          itemCount: risingStars.length,
          itemBuilder: (context, index) {
            final provider = risingStars[index];
            final rank = index + 1;
            
            return _buildLeaderboardCard(
              rank: rank,
              providerName: provider['name'] as String,
              category: provider['category'] as String,
              score: provider['score'] as int,
              completedServices: provider['completed'] as int,
              rating: provider['rating'] as double,
              tier: provider['tier'] as String,
              isCurrentUser: provider['isCurrentUser'] as bool,
              growth: provider['growth'] as int,
              delay: index * 50,
            );
          },
        );
      },
    );
  }

  Widget _buildCategoriesTab() {
    return ListView.builder(
      itemCount: _categories.length - 1, // Exclude "All Categories"
      itemBuilder: (context, index) {
        final category = _categories[index + 1];
        return _buildCategoryCard(
          category: category,
          topProvider: 'Rajesh Kumar',
          avgRating: 4.2 + (index * 0.1),
          totalProviders: 15 + (index * 5),
          delay: index * 50,
        );
      },
    );
  }

  Widget _buildLeaderboardCard({
    required int rank,
    required String providerName,
    required String category,
    required int score,
    required int completedServices,
    required double rating,
    required String tier,
    required bool isCurrentUser,
    int? growth,
    required int delay,
  }) {
    final rankColor = rank <= 3 ? _getRankColor(rank) : Colors.grey[700]!;
    final rankIcon = rank <= 3 ? _getRankIcon(rank) : null;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isCurrentUser ? AppTheme.primaryColor.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentUser ? AppTheme.primaryColor : Colors.grey[200]!,
          width: isCurrentUser ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: rank <= 3
                    ? LinearGradient(
                        colors: [rankColor, rankColor.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: rank <= 3 ? null : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                boxShadow: rank <= 3
                    ? [
                        BoxShadow(
                          color: rankColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: rankIcon != null
                    ? Text(rankIcon, style: const TextStyle(fontSize: 24))
                    : Text(
                        '$rank',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Provider info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          providerName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (isCurrentUser)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildStatChip(Icons.star, rating.toStringAsFixed(1), Colors.amber[700]!),
                      _buildStatChip(Icons.check_circle, '$completedServices', AppTheme.successColor),
                      _buildStatChip(Icons.emoji_events, tier, _getTierColor(tier)),
                      if (growth != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.trending_up, size: 12, color: Colors.green[700]),
                              const SizedBox(width: 2),
                              Text(
                                '+$growth%',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Score
            Column(
              children: [
                Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: rankColor,
                  ),
                ),
                Text(
                  'points',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate()
      .fadeIn(delay: delay.ms, duration: 400.ms)
      .slideX(begin: 0.2, end: 0, delay: delay.ms);
  }

  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String category,
    required String topProvider,
    required double avgRating,
    required int totalProviders,
    required int delay,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.category,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Top: $topProvider',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.star, size: 14, color: Colors.amber[700]),
                    const SizedBox(width: 4),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.people, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '$totalProviders providers',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    ).animate()
      .fadeIn(delay: delay.ms, duration: 400.ms)
      .slideX(begin: 0.2, end: 0, delay: delay.ms);
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return Colors.grey;
    }
  }

  String _getRankIcon(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '';
    }
  }

  Color _getTierColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'legend':
        return const Color(0xFFFFD700);
      case 'diamond':
        return const Color(0xFF00BCD4);
      case 'gold':
        return const Color(0xFFFFC107);
      case 'silver':
        return const Color(0xFF9E9E9E);
      case 'bronze':
        return const Color(0xFFCD7F32);
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> _generateMockLeaderboard(
    BookingProvider bookingProvider,
    ServiceProvider serviceProvider,
  ) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.currentUser?.id;
    final currentUserName = authProvider.currentUser?.name ?? 'You';
    final isProvider = authProvider.currentUser?.role == AppConstants.roleProvider;
    
    // Mock data with current user included if they're a provider
    final leaderboard = [
      {
        'name': 'Rajesh Kumar',
        'category': 'Plumbing',
        'score': 9850,
        'completed': 125,
        'rating': 4.9,
        'tier': 'Legend',
        'isCurrentUser': false,
      },
      {
        'name': 'Priya Sharma',
        'category': 'Electrical',
        'score': 8920,
        'completed': 98,
        'rating': 4.8,
        'tier': 'Diamond',
        'isCurrentUser': false,
      },
      {
        'name': 'Amit Patel',
        'category': 'Carpentry',
        'score': 8450,
        'completed': 87,
        'rating': 4.7,
        'tier': 'Diamond',
        'isCurrentUser': false,
      },
      {
        'name': 'Sneha Reddy',
        'category': 'Cleaning',
        'score': 7890,
        'completed': 76,
        'rating': 4.6,
        'tier': 'Gold',
        'isCurrentUser': false,
      },
      {
        'name': 'Vikram Singh',
        'category': 'Painting',
        'score': 7320,
        'completed': 65,
        'rating': 4.5,
        'tier': 'Gold',
        'isCurrentUser': false,
      },
    ];
    
    // Add current user if they're a provider
    if (isProvider) {
      final completedBookings = bookingProvider.providerBookings
          .where((b) => b.status == 'completed')
          .length;
      final score = completedBookings * 75 + 500;
      
      String tier = 'Bronze';
      if (completedBookings >= 100) tier = 'Legend';
      else if (completedBookings >= 50) tier = 'Diamond';
      else if (completedBookings >= 25) tier = 'Gold';
      else if (completedBookings >= 10) tier = 'Silver';
      
      leaderboard.add({
        'name': currentUserName,
        'category': 'Various',
        'score': score,
        'completed': completedBookings,
        'rating': 4.2,
        'tier': tier,
        'isCurrentUser': true,
      });
    }
    
    // Sort by score
    leaderboard.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    
    return leaderboard;
  }

  List<Map<String, dynamic>> _generateRisingStarsData(
    BookingProvider bookingProvider,
    ServiceProvider serviceProvider,
  ) {
    final leaderboard = _generateMockLeaderboard(bookingProvider, serviceProvider);
    
    // Add growth percentage to each provider
    return leaderboard.map((provider) {
      return {
        ...provider,
        'growth': 15 + (provider['completed'] as int) % 25,
      };
    }).toList();
  }
}

/// Confetti Painter for celebration effect
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final math.Random _random = math.Random(42); // Fixed seed for consistent pattern
  
  _ConfettiPainter({required this.progress});
  
  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFE23744), // Red
      const Color(0xFF4CAF50), // Green
      const Color(0xFF2196F3), // Blue
      const Color(0xFFFF9800), // Orange
      const Color(0xFF9C27B0), // Purple
    ];
    
    for (int i = 0; i < 50; i++) {
      final x = _random.nextDouble() * size.width;
      final startY = -50.0;
      final endY = size.height + 50;
      final y = startY + (endY - startY) * progress;
      
      // Add some horizontal drift
      final drift = math.sin(progress * math.pi * 2 + i) * 30;
      
      final paint = Paint()
        ..color = colors[i % colors.length].withOpacity((1 - progress) * 0.8);
      
      // Draw different shapes
      if (i % 3 == 0) {
        // Circle
        canvas.drawCircle(Offset(x + drift, y), 4 + (i % 4), paint);
      } else if (i % 3 == 1) {
        // Rectangle
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x + drift, y), width: 6, height: 10),
          paint,
        );
      } else {
        // Star-like
        final path = Path();
        final cx = x + drift;
        final cy = y;
        final r = 5.0;
        for (int j = 0; j < 5; j++) {
          final angle = (j * 144 - 90) * math.pi / 180;
          final px = cx + r * math.cos(angle);
          final py = cy + r * math.sin(angle);
          if (j == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }
  
  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

