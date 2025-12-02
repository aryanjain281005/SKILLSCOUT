import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';
import 'reviews_list_screen.dart';

class ProviderDetailScreen extends StatefulWidget {
  final String providerId;
  final String providerName;

  const ProviderDetailScreen({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      bookingProvider.loadProviderBookings(widget.providerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, child) {
          final bookings = bookingProvider.providerBookings
              .where((b) => b.providerId == widget.providerId)
              .toList();
          final completedBookings = bookings.where((b) => b.status == 'completed').toList();
          final totalRevenue = completedBookings.fold<double>(0, (sum, b) => sum + (b.totalPrice ?? 0.0));

          return CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildProfileHeader(completedBookings.length, totalRevenue),
                    const SizedBox(height: 16),
                    _buildSkillRatingsSection(bookings, completedBookings),
                    const SizedBox(height: 16),
                    _buildCertificationTiersSection(completedBookings.length, totalRevenue),
                    const SizedBox(height: 16),
                    _buildStatsSection(bookings, completedBookings),
                    const SizedBox(height: 16),
                    _buildReviewsButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(60, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Provider Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(int completedCount, double revenue) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppTheme.primaryColor,
            child: Text(
              widget.providerName.isNotEmpty ? widget.providerName[0].toUpperCase() : 'P',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 16),
          Text(
            widget.providerName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildMiniStat(Icons.check_circle, '$completedCount', 'Completed'),
              const SizedBox(width: 24),
              _buildMiniStat(Icons.account_balance_wallet, '₹${revenue.toStringAsFixed(0)}', 'Revenue'),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildMiniStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSkillRatingsSection(List<dynamic> bookings, List<dynamic> completedBookings) {
    final totalBookings = bookings.length;
    final completionRate = totalBookings > 0 ? (completedBookings.length / totalBookings) : 0.0;
    final baseRating = 5.0 + (completionRate * 3.5);

    final skills = [
      {
        'name': 'Speed & Efficiency',
        'icon': Icons.speed,
        'color': const Color(0xFF2196F3),
        'score': (baseRating + (totalBookings > 10 ? 0.8 : 0.3)).clamp(0, 10),
        'description': 'Fast turnaround times',
      },
      {
        'name': 'Work Quality',
        'icon': Icons.workspace_premium,
        'color': const Color(0xFFFFC107),
        'score': (baseRating + (completedBookings.length > 8 ? 1.0 : 0.2)).clamp(0, 10),
        'description': 'High-quality results',
      },
      {
        'name': 'Communication',
        'icon': Icons.chat_bubble_outline,
        'color': const Color(0xFF00C853),
        'score': (baseRating + 0.5).clamp(0, 10),
        'description': 'Clear & responsive',
      },
      {
        'name': 'Problem Solving',
        'icon': Icons.psychology,
        'color': const Color(0xFF9C27B0),
        'score': (baseRating + (totalBookings > 5 ? 0.7 : 0.1)).clamp(0, 10),
        'description': 'Creative solutions',
      },
      {
        'name': 'Value for Money',
        'icon': Icons.attach_money,
        'color': const Color(0xFFFF5722),
        'score': (baseRating + 0.4).clamp(0, 10),
        'description': 'Competitive pricing',
      },
      {
        'name': 'Reliability',
        'icon': Icons.verified_user,
        'color': const Color(0xFF00BCD4),
        'score': (baseRating + (completionRate * 1.5)).clamp(0, 10),
        'description': 'Consistent delivery',
      },
    ];

    final avgScore = skills.fold<double>(0, (sum, skill) => sum + (skill['score'] as double)) / skills.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.05),
            AppTheme.secondaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.stars,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Professional Skills',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Based on ${totalBookings} service${totalBookings != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getScoreColor(avgScore).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getScoreColor(avgScore).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      color: _getScoreColor(avgScore),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      avgScore.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(avgScore),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...skills.asMap().entries.map((entry) {
            final index = entry.key;
            final skill = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: index < skills.length - 1 ? 16 : 0),
              child: _buildSkillBar(
                skill['name'] as String,
                skill['icon'] as IconData,
                skill['color'] as Color,
                skill['score'] as double,
                skill['description'] as String,
                index,
              ),
            );
          }).toList(),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildSkillBar(String name, IconData icon, Color color, double score, String description, int index) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '${score.toStringAsFixed(1)}/10',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 1000 + (index * 100)),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: score / 10),
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(color),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCertificationTiersSection(int completedCount, double revenue) {
    final tierInfo = _calculateCurrentTier(completedCount, revenue);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (tierInfo['color'] as Color).withOpacity(0.1),
            (tierInfo['color'] as Color).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (tierInfo['color'] as Color).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (tierInfo['color'] as Color).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (tierInfo['color'] as Color).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  tierInfo['icon'] as IconData,
                  color: tierInfo['color'] as Color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          tierInfo['name'] as String,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: tierInfo['color'] as Color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tierInfo['badge'] as String,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Certification Tier',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (tierInfo['benefits'] as List<String>).map((benefit) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 14,
                      color: tierInfo['color'] as Color,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      benefit,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildStatsSection(List<dynamic> bookings, List<dynamic> completedBookings) {
    final completionRate = bookings.isNotEmpty ? (completedBookings.length / bookings.length * 100) : 0.0;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'Performance Stats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Completion Rate',
                  '${completionRate.toStringAsFixed(0)}%',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Total Bookings',
                  '${bookings.length}',
                  Icons.calendar_today,
                  Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 9.0) return const Color(0xFF00C853);
    if (score >= 7.5) return const Color(0xFF64DD17);
    if (score >= 6.0) return const Color(0xFFFFC107);
    if (score >= 4.5) return const Color(0xFFFF9800);
    return const Color(0xFFE53935);
  }

  Map<String, dynamic> _calculateCurrentTier(int completedCount, double revenue) {
    if (completedCount >= 100 && revenue >= 100000) {
      return {
        'name': 'Legend',
        'badge': '👑',
        'icon': Icons.emoji_events,
        'color': const Color(0xFFFFD700),
        'benefits': ['Premium badge', 'Priority placement', 'VIP support', 'Featured listing'],
      };
    }
    if (completedCount >= 50 && revenue >= 50000) {
      return {
        'name': 'Diamond',
        'badge': '💎',
        'icon': Icons.diamond,
        'color': const Color(0xFF00BCD4),
        'benefits': ['Diamond badge', 'Enhanced visibility', 'Priority support'],
      };
    }
    if (completedCount >= 25 && revenue >= 25000) {
      return {
        'name': 'Gold',
        'badge': '🥇',
        'icon': Icons.workspace_premium,
        'color': const Color(0xFFFFC107),
        'benefits': ['Gold badge', 'Increased visibility', 'Performance insights'],
      };
    }
    if (completedCount >= 10 && revenue >= 10000) {
      return {
        'name': 'Silver',
        'badge': '🥈',
        'icon': Icons.military_tech,
        'color': const Color(0xFF9E9E9E),
        'benefits': ['Silver badge', 'Basic analytics', 'Standard support'],
      };
    }
    return {
      'name': 'Bronze',
      'badge': '🥉',
      'icon': Icons.star_outline,
      'color': const Color(0xFFCD7F32),
      'benefits': ['Bronze badge', 'Basic features', 'Community support'],
    };
  }

  Widget _buildReviewsButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReviewsListScreen(providerId: widget.providerId),
            ),
          );
        },
        icon: const Icon(Icons.rate_review),
        label: const Text('View All Reviews'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6366F1),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 600.ms).slideY(begin: 0.2, end: 0);
  }
}
