import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

/// Modern Animated SKILLSCOUT Logo
/// Features a "Search & Connect" concept with a magnifying glass and interlocking hands
class SkillScoutLogo extends StatefulWidget {
  final double size;
  final bool animate;
  final bool showText;

  const SkillScoutLogo({
    super.key,
    this.size = 120,
    this.animate = true,
    this.showText = true,
  });

  @override
  State<SkillScoutLogo> createState() => _SkillScoutLogoState();
}

class _SkillScoutLogoState extends State<SkillScoutLogo> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    if (widget.animate) {
      _controller.repeat();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _ModernLogoPainter(
              animation: _controller,
              primaryColor: const Color(0xFF9B1C42),
              accentColor: const Color(0xFFE91E63),
            ),
          ),
        ),
        if (widget.showText) ...[
          const SizedBox(height: 24),
          _LogoText(size: widget.size, animate: widget.animate),
        ],
      ],
    );
  }
}

class _ModernLogoPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;

  _ModernLogoPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    // Animation Phases
    // 0.0 - 0.2: Entry (Scale up)
    // 0.2 - 0.5: Search (Rotate handle)
    // 0.5 - 0.8: Connect (Hands slide in)
    // 0.8 - 1.0: Pulse (Glow)
    
    final entry = CurvedAnimation(
      parent: animation, 
      curve: const Interval(0.0, 0.2, curve: Curves.elasticOut)
    ).value;
    
    final rotate = CurvedAnimation(
      parent: animation, 
      curve: const Interval(0.2, 0.5, curve: Curves.easeInOutBack)
    ).value;
    
    final connect = CurvedAnimation(
      parent: animation, 
      curve: const Interval(0.5, 0.8, curve: Curves.elasticOut)
    ).value;
    
    final pulse = CurvedAnimation(
      parent: animation, 
      curve: const Interval(0.8, 1.0, curve: Curves.easeOut)
    ).value;

    // 1. Pulse Effect (Background Rings)
    if (pulse > 0) {
      final pulsePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = accentColor.withOpacity((1 - pulse) * 0.6);
      
      canvas.drawCircle(center, radius * (0.85 + pulse * 0.3), pulsePaint);
      canvas.drawCircle(center, radius * (0.85 + pulse * 0.15), pulsePaint);
    }

    // 2. Magnifying Glass Lens (Main Circle)
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryColor.withOpacity(0.9),
          primaryColor,
        ],
        center: Alignment.topLeft,
        radius: 1.2,
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.85 * entry));

    // Draw lens background with shadow
    canvas.drawCircle(center, radius * 0.85 * entry, bgPaint);
    
    // Lens rim
    if (entry > 0) {
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.08
        ..color = Colors.white.withOpacity(0.2);
      canvas.drawCircle(center, radius * 0.85 * entry, rimPaint);
    }

    // 3. Magnifying Glass Handle
    if (entry > 0) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      // Rotate handle from -90 deg to 45 deg
      final startAngle = -math.pi / 2;
      final endAngle = math.pi / 4;
      final currentAngle = startAngle + (endAngle - startAngle) * rotate;
      
      canvas.rotate(currentAngle);
      
      final handlePaint = Paint()
        ..color = primaryColor
        ..strokeWidth = radius * 0.25
        ..strokeCap = StrokeCap.round;
        
      // Draw handle extending from the circle
      // Start at edge of circle
      final handleStart = radius * 0.85 * entry;
      final handleLength = radius * 0.4 * entry;
      
      canvas.drawLine(
        Offset(handleStart, 0),
        Offset(handleStart + handleLength, 0),
        handlePaint,
      );
      
      // Handle highlight
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..strokeWidth = radius * 0.08
        ..strokeCap = StrokeCap.round;
        
      canvas.drawLine(
        Offset(handleStart + handleLength * 0.2, -radius * 0.05),
        Offset(handleStart + handleLength * 0.8, -radius * 0.05),
        highlightPaint,
      );
      
      canvas.restore();
    }

    // 4. Inner Icon: Stylized Handshake / "S"
    if (entry > 0.5) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      
      // Scale up the icon
      final iconScale = math.min(1.0, (entry - 0.5) * 2);
      canvas.scale(iconScale);

      final iconPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      // Slide offset for connection animation
      final slideOffset = (1 - connect) * radius * 0.4;
      
      // Top Hand (Coming from top-left)
      final path1 = Path();
      // Start near center
      path1.moveTo(-radius * 0.1 - slideOffset, -radius * 0.1);
      // Curve up and left (Thumb/Top of hand)
      path1.cubicTo(
        -radius * 0.3 - slideOffset, -radius * 0.3, 
        -radius * 0.5 - slideOffset, -radius * 0.1, 
        -radius * 0.4 - slideOffset, radius * 0.1
      );
      // Curve down and right (Fingers)
      path1.cubicTo(
        -radius * 0.3 - slideOffset, radius * 0.3, 
        -radius * 0.1 - slideOffset, radius * 0.2, 
        0.0 - slideOffset, 0.0
      );
      path1.close();
      
      // Bottom Hand (Coming from bottom-right)
      final path2 = Path();
      path2.moveTo(radius * 0.1 + slideOffset, radius * 0.1);
      path2.cubicTo(
        radius * 0.3 + slideOffset, radius * 0.3, 
        radius * 0.5 + slideOffset, radius * 0.1, 
        radius * 0.4 + slideOffset, -radius * 0.1
      );
      path2.cubicTo(
        radius * 0.3 + slideOffset, -radius * 0.3, 
        radius * 0.1 + slideOffset, -radius * 0.2, 
        0.0 + slideOffset, 0.0
      );
      path2.close();

      canvas.drawPath(path1, iconPaint);
      canvas.drawPath(path2, iconPaint);

      // Connection Sparkle/Star in the middle
      if (connect > 0.8) {
        final sparkleScale = (math.sin(pulse * math.pi * 2) + 1) / 2; // 0 to 1
        
        final starPaint = Paint()..color = Colors.white;
        
        canvas.save();
        canvas.scale(sparkleScale);
        
        // Draw a 4-pointed star
        final starPath = Path();
        const starSize = 10.0;
        starPath.moveTo(0, -starSize);
        starPath.quadraticBezierTo(0, 0, starSize, 0);
        starPath.quadraticBezierTo(0, 0, 0, starSize);
        starPath.quadraticBezierTo(0, 0, -starSize, 0);
        starPath.quadraticBezierTo(0, 0, 0, -starSize);
        starPath.close();
        
        canvas.drawPath(starPath, starPaint);
        canvas.restore();
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ModernLogoPainter oldDelegate) => true;
}

class _LogoText extends StatelessWidget {
  final double size;
  final bool animate;

  const _LogoText({required this.size, required this.animate});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'SKILLSCOUT',
          style: TextStyle(
            fontSize: size * 0.24,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 4),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search, color: Colors.white, size: size * 0.12),
              const SizedBox(width: 6),
              Text(
                'FIND • BOOK • EXCEL',
                style: TextStyle(
                  fontSize: size * 0.11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact logo for use in app bars
class CompactSkillScoutLogo extends StatelessWidget {
  final double size;
  const CompactSkillScoutLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ModernLogoPainter(
          animation: const AlwaysStoppedAnimation(1.0), // Show final state
          primaryColor: const Color(0xFF9B1C42),
          accentColor: const Color(0xFFE91E63),
        ),
      ),
    );
  }
}
