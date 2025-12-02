import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

/// Profile Screen - View and edit user profile
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _isSaving = false;
  
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = authProvider.currentUser?.name ?? '';
    _phoneController.text = authProvider.currentUser?.phone ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final authService = AuthService();
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authService.updateProfile(
        userId: authProvider.currentUser?.id ?? '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (!mounted) return;

      // Refresh user data
      authProvider.loadCurrentUser();
      
      if (mounted) {
        UIUtils.showSuccess(context, 'Profile updated successfully');
        setState(() {
          _isEditing = false;
          _isSaving = false;
        });
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showError(context, 'Failed to update profile');
        setState(() => _isSaving = false);
      }
    }
  }

  void _cancelEdit() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _nameController.text = authProvider.currentUser?.name ?? '';
      _phoneController.text = authProvider.currentUser?.phone ?? '';
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit Profile',
            )
          else
            TextButton(
              onPressed: _cancelEdit,
              child: const Text('Cancel'),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppTheme.primaryColor,
                      child: Text(
                        user?.name?.isNotEmpty == true ? user!.name!.substring(0, 1).toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                    if (_isEditing)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppTheme.accentColor,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 20,
                            color: Colors.white,
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                      ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Name
                if (_isEditing)
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ).animate().fadeIn().slideX(begin: -0.1, end: 0)
                else
                  _ProfileField(
                    icon: Icons.person_outline,
                    label: 'Name',
                    value: user?.name ?? 'N/A',
                  ).animate().fadeIn(delay: 100.ms),
                
                const SizedBox(height: 16),
                
                // Email (Read-only)
                _ProfileField(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user?.email ?? 'N/A',
                ).animate().fadeIn(delay: 200.ms),
                
                const SizedBox(height: 16),
                
                // Phone
                if (_isEditing)
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      return null;
                    },
                  ).animate().fadeIn().slideX(begin: -0.1, end: 0)
                else
                  _ProfileField(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: user?.phone ?? 'N/A',
                  ).animate().fadeIn(delay: 300.ms),
                
                const SizedBox(height: 16),
                
                // Role
                _ProfileField(
                  icon: user?.role == AppConstants.roleProvider 
                      ? Icons.work_outline 
                      : Icons.person_outline,
                  label: 'Account Type',
                  value: user?.role == AppConstants.roleProvider 
                      ? 'Service Provider' 
                      : 'Client',
                ).animate().fadeIn(delay: 400.ms),
                
                // Provider Skill Ratings (only for providers)
                if (user?.role == AppConstants.roleProvider) ...[
                  const SizedBox(height: 32),
                  _buildSkillRatingsSection().animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 24),
                  _buildCertificationTiersSection().animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
                ],
                
                const SizedBox(height: 32),
                
                // Save Button (Edit Mode)
                if (_isEditing)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Save Changes'),
                    ),
                  ).animate().fadeIn().scale()
                else
                  Column(
                    children: [
                      // Sign Out Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Sign Out'),
                                content: const Text('Are you sure you want to sign out?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.errorColor,
                                    ),
                                    child: const Text('Sign Out'),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed == true && mounted) {
                              await authProvider.signOut();
                              if (mounted) {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                                  (route) => false,
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign Out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.errorColor,
                            side: const BorderSide(color: AppTheme.errorColor),
                          ),
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                      
                      const SizedBox(height: 16),
                      
                      // App Version
                      Text(
                        'Version 1.0.0',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ).animate().fadeIn(delay: 600.ms),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkillRatingsSection() {
    return Consumer<BookingProvider>(
      builder: (context, bookingProvider, child) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final bookings = bookingProvider.providerBookings;
        
        // Calculate skill ratings from booking data
        final completedBookings = bookings.where((b) => b.status == 'completed').toList();
        final totalBookings = bookings.length;
        
        // Calculate dynamic ratings based on actual performance
        final completionRate = totalBookings > 0 ? (completedBookings.length / totalBookings) : 0.0;
        final baseRating = 5.0 + (completionRate * 3.5); // 5.0 to 8.5 range
        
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppTheme.primaryColor.withOpacity(0.7),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ratings improve with completed services and positive feedback',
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
        );
      },
    );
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

  Color _getScoreColor(double score) {
    if (score >= 9.0) return const Color(0xFF00C853);
    if (score >= 7.5) return const Color(0xFF64DD17);
    if (score >= 6.0) return const Color(0xFFFFC107);
    if (score >= 4.5) return const Color(0xFFFF9800);
    return const Color(0xFFE53935);
  }

  Widget _buildCertificationTiersSection() {
    return Consumer<BookingProvider>(
      builder: (context, bookingProvider, child) {
        final bookings = bookingProvider.providerBookings;
        final completedBookings = bookings.where((b) => b.status == 'completed').toList();
        final totalRevenue = completedBookings.fold<double>(0, (sum, b) => sum + (b.totalPrice ?? 0.0));
        
        // Calculate current tier
        final tierInfo = _calculateCurrentTier(completedBookings.length, totalRevenue);
        
        return Container(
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
                          'Professional Tier',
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
              const SizedBox(height: 20),
              
              // Current tier benefits
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[200]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Benefits',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...(tierInfo['benefits'] as List<String>).map((benefit) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16,
                              color: tierInfo['color'] as Color,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                benefit,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              
              // Progress to next tier
              if (tierInfo['nextTier'] != null) ...[
                const SizedBox(height: 16),
                _buildNextTierProgress(
                  tierInfo['nextTier'] as Map<String, dynamic>,
                  completedBookings.length,
                  totalRevenue,
                ),
              ] else ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        (tierInfo['color'] as Color).withOpacity(0.2),
                        (tierInfo['color'] as Color).withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events,
                        color: tierInfo['color'] as Color,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '🎉 Maximum tier achieved! You\'re a legend!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: tierInfo['color'] as Color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Map<String, dynamic> _calculateCurrentTier(int completedCount, double revenue) {
    // Legend Tier - Elite status
    if (completedCount >= 100 && revenue >= 100000) {
      return {
        'name': 'Legend',
        'badge': '👑',
        'icon': Icons.emoji_events,
        'color': const Color(0xFFFFD700), // Gold
        'benefits': [
          'Premium profile badge',
          'Priority placement in search',
          'VIP customer support',
          'Featured in top providers',
          'Exclusive promotional opportunities',
        ],
        'nextTier': null,
      };
    }
    
    // Diamond Tier - Top performer
    if (completedCount >= 50 && revenue >= 50000) {
      return {
        'name': 'Diamond',
        'badge': '💎',
        'icon': Icons.diamond,
        'color': const Color(0xFF00BCD4), // Cyan
        'benefits': [
          'Diamond profile badge',
          'Enhanced visibility',
          'Priority customer support',
          'Advanced analytics access',
        ],
        'nextTier': {
          'name': 'Legend',
          'requiredServices': 100,
          'requiredRevenue': 100000.0,
        },
      };
    }
    
    // Gold Tier - Experienced professional
    if (completedCount >= 25 && revenue >= 25000) {
      return {
        'name': 'Gold',
        'badge': '🥇',
        'icon': Icons.workspace_premium,
        'color': const Color(0xFFFFC107), // Amber
        'benefits': [
          'Gold profile badge',
          'Increased profile visibility',
          'Performance insights',
          'Early feature access',
        ],
        'nextTier': {
          'name': 'Diamond',
          'requiredServices': 50,
          'requiredRevenue': 50000.0,
        },
      };
    }
    
    // Silver Tier - Growing provider
    if (completedCount >= 10 && revenue >= 10000) {
      return {
        'name': 'Silver',
        'badge': '🥈',
        'icon': Icons.military_tech,
        'color': const Color(0xFF9E9E9E), // Grey
        'benefits': [
          'Silver profile badge',
          'Basic analytics',
          'Standard support',
          'Profile customization',
        ],
        'nextTier': {
          'name': 'Gold',
          'requiredServices': 25,
          'requiredRevenue': 25000.0,
        },
      };
    }
    
    // Bronze Tier - Entry level
    return {
      'name': 'Bronze',
      'badge': '🥉',
      'icon': Icons.star_outline,
      'color': const Color(0xFFCD7F32), // Bronze color
      'benefits': [
        'Bronze profile badge',
        'Basic profile features',
        'Community support',
        'Getting started guide',
      ],
      'nextTier': {
        'name': 'Silver',
        'requiredServices': 10,
        'requiredRevenue': 10000.0,
      },
    };
  }

  Widget _buildNextTierProgress(Map<String, dynamic> nextTier, int currentServices, double currentRevenue) {
    final requiredServices = nextTier['requiredServices'] as int;
    final requiredRevenue = nextTier['requiredRevenue'] as double;
    final servicesProgress = (currentServices / requiredServices).clamp(0.0, 1.0);
    final revenueProgress = (currentRevenue / requiredRevenue).clamp(0.0, 1.0);
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                size: 16,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                'Progress to ${nextTier['name']}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Services progress
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Completed Services',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    '$currentServices / $requiredServices',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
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
                  tween: Tween(begin: 0.0, end: servicesProgress),
                  builder: (context, value, child) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                    );
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Revenue progress
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Revenue',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    '₹${currentRevenue.toStringAsFixed(0)} / ₹${requiredRevenue.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  tween: Tween(begin: 0.0, end: revenueProgress),
                  builder: (context, value, child) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(AppTheme.successColor),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
