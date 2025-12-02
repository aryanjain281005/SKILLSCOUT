import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

/// Professional Handshake SKILLSCOUT Logo - Trust & Connection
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

class _SkillScoutLogoState extends State<SkillScoutLogo>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    if (widget.animate) {
      _pulseController.repeat(reverse: true);
      _shakeController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HandshakeLogoIcon(
          size: widget.size,
          pulseController: _pulseController,
          shakeController: _shakeController,
        ),
        
        if (widget.showText) ...[
          const SizedBox(height: 16),
          _LogoText(size: widget.size, animate: widget.animate),
        ],
      ],
    );
  }
}

class _HandshakeLogoIcon extends StatelessWidget {
  final double size;
  final AnimationController pulseController;
  final AnimationController shakeController;

  const _HandshakeLogoIcon({
    required this.size,
    required this.pulseController,
    required this.shakeController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([pulseController, shakeController]),
      builder: (context, child) {
        final pulse = pulseController.value;
        final shake = shakeController.value;
        
        return Transform.scale(
          scale: 1.0 + (pulse * 0.08),
          child: Transform.translate(
            offset: Offset(math.sin(shake * math.pi * 2) * 2, 0),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF9B1C42), // Maroon/Wine color from screenshot
                    Color(0xFFB8274C), // Lighter maroon
                  ],
                ),
                borderRadius: BorderRadius.circular(size * 0.28), // Rounded square like screenshot
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9B1C42).withOpacity(0.4 + pulse * 0.3),
                    blurRadius: 25 + pulse * 15,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: const Color(0xFFB8274C).withOpacity(0.3 + pulse * 0.2),
                    blurRadius: 35 + pulse * 10,
                    offset: const Offset(0, 15),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background circles for depth
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _BackgroundCirclesPainter(pulse),
                    ),
                  ),
                  
                  // Handshake icon
                  CustomPaint(
                    size: Size(size * 0.6, size * 0.6),
                    painter: _HandshakeIconPainter(pulse),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).animate()
      .scale(
        duration: 600.ms,
        curve: Curves.elasticOut,
      )
      .fadeIn(duration: 400.ms);
  }
}

class _BackgroundCirclesPainter extends CustomPainter {
  final double animationValue;
  
  _BackgroundCirclesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw subtle background circles for depth
    canvas.drawCircle(center, size.width * 0.35, paint);
    
    paint.color = Colors.white.withOpacity(0.05);
    canvas.drawCircle(center, size.width * 0.42, paint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundCirclesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class _HandshakeIconPainter extends CustomPainter {
  final double animationValue;
  
  _HandshakeIconPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final centerY = h / 2;

    // Left hand (coming from left side)
    final leftHandPath = Path();
    
    // Left wrist/arm
    leftHandPath.moveTo(w * 0.15, centerY + h * 0.15);
    leftHandPath.lineTo(w * 0.25, centerY + h * 0.1);
    
    // Left palm
    leftHandPath.quadraticBezierTo(
      w * 0.3, centerY,
      w * 0.38, centerY - h * 0.05,
    );
    
    // Left fingers wrapping
    leftHandPath.quadraticBezierTo(
      w * 0.42, centerY - h * 0.08,
      w * 0.46, centerY - h * 0.06,
    );
    
    // Left thumb
    leftHandPath.lineTo(w * 0.48, centerY);
    leftHandPath.lineTo(w * 0.44, centerY + h * 0.05);
    leftHandPath.quadraticBezierTo(
      w * 0.35, centerY + h * 0.12,
      w * 0.25, centerY + h * 0.15,
    );
    leftHandPath.lineTo(w * 0.18, centerY + h * 0.2);
    leftHandPath.close();

    canvas.drawPath(leftHandPath, paint);

    // Right hand (coming from right side)
    final rightHandPath = Path();
    
    // Right wrist/arm
    rightHandPath.moveTo(w * 0.85, centerY + h * 0.15);
    rightHandPath.lineTo(w * 0.75, centerY + h * 0.1);
    
    // Right palm
    rightHandPath.quadraticBezierTo(
      w * 0.7, centerY,
      w * 0.62, centerY - h * 0.05,
    );
    
    // Right fingers wrapping
    rightHandPath.quadraticBezierTo(
      w * 0.58, centerY - h * 0.08,
      w * 0.54, centerY - h * 0.06,
    );
    
    // Right thumb
    rightHandPath.lineTo(w * 0.52, centerY);
    rightHandPath.lineTo(w * 0.56, centerY + h * 0.05);
    rightHandPath.quadraticBezierTo(
      w * 0.65, centerY + h * 0.12,
      w * 0.75, centerY + h * 0.15,
    );
    rightHandPath.lineTo(w * 0.82, centerY + h * 0.2);
    rightHandPath.close();

    canvas.drawPath(rightHandPath, paint);

    // Connection/handshake area (overlapping fingers)
    final connectionPath = Path();
    connectionPath.moveTo(w * 0.46, centerY - h * 0.06);
    connectionPath.lineTo(w * 0.54, centerY - h * 0.06);
    connectionPath.lineTo(w * 0.54, centerY + h * 0.02);
    connectionPath.lineTo(w * 0.46, centerY + h * 0.02);
    connectionPath.close();
    
    paint.color = Colors.white.withOpacity(0.9);
    canvas.drawPath(connectionPath, paint);

    // Add finger lines for detail
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.5;
    paint.color = Colors.white.withOpacity(0.3);
    
    // Left hand fingers
    canvas.drawLine(
      Offset(w * 0.36, centerY - h * 0.02),
      Offset(w * 0.44, centerY - h * 0.04),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.38, centerY + h * 0.02),
      Offset(w * 0.45, centerY),
      paint,
    );
    
    // Right hand fingers
    canvas.drawLine(
      Offset(w * 0.64, centerY - h * 0.02),
      Offset(w * 0.56, centerY - h * 0.04),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.62, centerY + h * 0.02),
      Offset(w * 0.55, centerY),
      paint,
    );

    // Small sparkle/connection effect at handshake point
    if (animationValue > 0.5) {
      final sparkleOpacity = (math.sin(animationValue * math.pi * 4) * 0.5 + 0.5) * 0.6;
      paint.style = PaintingStyle.fill;
      paint.color = Colors.white.withOpacity(sparkleOpacity);
      
      // Top sparkle
      final topSparkle = Path();
      topSparkle.moveTo(centerX, centerY - h * 0.12);
      topSparkle.lineTo(centerX - w * 0.015, centerY - h * 0.1);
      topSparkle.lineTo(centerX, centerY - h * 0.08);
      topSparkle.lineTo(centerX + w * 0.015, centerY - h * 0.1);
      topSparkle.close();
      canvas.drawPath(topSparkle, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HandshakeIconPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class _LogoText extends StatelessWidget {
  final double size;
  final bool animate;

  const _LogoText({
    required this.size,
    required this.animate,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.25;
    final badgeSize = fontSize * 0.38;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main title with gradient
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.accentColor,
            ],
          ).createShader(bounds),
          child: Text(
            'SKILLSCOUT',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  offset: const Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ).animate(onPlay: (controller) {
          if (animate) controller.repeat(reverse: true);
        }).shimmer(
          duration: 2000.ms,
          color: Colors.white.withOpacity(0.2),
        ),
        
        const SizedBox(height: 8),
        
        // Tagline badge
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: badgeSize * 1.2,
            vertical: badgeSize * 0.5,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.15),
                AppTheme.accentColor.withOpacity(0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(badgeSize * 1.5),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            'Find • Book • Excel',
            style: TextStyle(
              fontSize: badgeSize,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
              letterSpacing: 1,
            ),
          ),
        ).animate()
          .fadeIn(delay: 200.ms, duration: 400.ms)
          .slideY(begin: 0.3, end: 0, curve: Curves.easeOut),
      ],
    );
  }
}

/// Compact logo for use in app bars
class CompactSkillScoutLogo extends StatelessWidget {
  final double size;

  const CompactSkillScoutLogo({
    super.key,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF9B1C42), // Maroon/Wine color
                Color(0xFFB8274C), // Lighter maroon
              ],
            ),
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF9B1C42).withOpacity(0.25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: Size(size * 0.6, size * 0.6),
              painter: _HandshakeIconPainter(0.5),
            ),
          ),
        ),
        SizedBox(width: size * 0.3),
        Text(
          'SKILLSCOUT',
          style: TextStyle(
            fontSize: size * 0.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}