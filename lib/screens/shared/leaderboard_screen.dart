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

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildFilters(),
                _buildTabSection(),
                _buildTabContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.leaderboard,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Leaderboard',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Top performers in your area',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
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
                  Row(
                    children: [
                      _buildStatChip(Icons.star, rating.toStringAsFixed(1), Colors.amber[700]!),
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.check_circle, '$completedServices', AppTheme.successColor),
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.emoji_events, tier, _getTierColor(tier)),
                      if (growth != null) ...[
                        const SizedBox(width: 8),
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
