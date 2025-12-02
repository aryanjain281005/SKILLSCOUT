import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/skillscout_logo.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../client/new_client_home_screen.dart';
import '../provider/new_provider_home_screen.dart';

/// Splash Screen - Initial loading screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Wait for animation
    await Future.delayed(const Duration(seconds: 2));
    
    // Try to restore session and load current user
    debugPrint('Checking for existing session...');
    await authProvider.loadCurrentUser();
    
    if (!mounted) return;
    
    // Navigate based on authentication status
    if (authProvider.isAuthenticated) {
      debugPrint('Session restored! User: ${authProvider.currentUser?.name}, Role: ${authProvider.currentUser?.role}');
      
      if (authProvider.isClient) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NewClientHomeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NewProviderHomeScreen()),
        );
      }
    } else {
      debugPrint('No active session found, redirecting to login');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated SKILLSCOUT Logo
              const SkillScoutLogo(
                size: 150,
                animate: true,
                showText: true,
              ),
              
              const SizedBox(height: 50),
              
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }
}
