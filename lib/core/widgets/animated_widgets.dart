import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

/// Premium Page Route Transitions
class FadeScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  FadeScalePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 400),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            
            return FadeTransition(
              opacity: curvedAnimation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(curvedAnimation),
                child: child,
              ),
            );
          },
        );
}

class SlideUpPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  SlideUpPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 500),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutExpo,
              reverseCurve: Curves.easeInExpo,
            );
            
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: FadeTransition(
                opacity: curvedAnimation,
                child: child,
              ),
            );
          },
        );
}

class SharedAxisPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  SharedAxisPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            
            return FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(curvedAnimation),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(curvedAnimation),
                child: child,
              ),
            );
          },
        );
}

/// Animated Shimmer Loading Widget
class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  
  const ShimmerLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    ).animate(onPlay: (c) => c.repeat())
     .shimmer(duration: 1200.ms, color: Colors.grey.shade300);
  }
}

/// Skeleton Card for Loading States
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerLoading(width: 60, height: 60, borderRadius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerLoading(width: 120, height: 16),
                    const SizedBox(height: 8),
                    ShimmerLoading(
                      width: MediaQuery.of(context).size.width * 0.4,
                      height: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerLoading(height: 12),
          const SizedBox(height: 8),
          const ShimmerLoading(width: 200, height: 12),
        ],
      ),
    );
  }
}

/// Staggered Grid Animation Helper
class StaggeredGridItem extends StatelessWidget {
  final Widget child;
  final int index;
  final int delayMultiplier;
  
  const StaggeredGridItem({
    super.key,
    required this.child,
    required this.index,
    this.delayMultiplier = 100,
  });

  @override
  Widget build(BuildContext context) {
    return child.animate()
      .fadeIn(delay: Duration(milliseconds: index * delayMultiplier))
      .slideY(
        begin: 0.2,
        end: 0,
        delay: Duration(milliseconds: index * delayMultiplier),
        curve: Curves.easeOutCubic,
      );
  }
}

/// Bounce Button with Scale Animation
class BounceButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleAmount;
  
  const BounceButton({
    super.key,
    required this.child,
    this.onTap,
    this.scaleAmount = 0.95,
  });

  @override
  State<BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<BounceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleAmount,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: widget.child,
          );
        },
      ),
    );
  }
}

/// Animated Counter Widget
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;
  final String prefix;
  final String suffix;
  
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 800),
    this.prefix = '',
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(
          '$prefix$value$suffix',
          style: style ?? Theme.of(context).textTheme.headlineMedium,
        );
      },
    );
  }
}

/// Floating Action Button with Pulse Animation
class PulsingFAB extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  
  const PulsingFAB({
    super.key,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  State<PulsingFAB> createState() => _PulsingFABState();
}

class _PulsingFABState extends State<PulsingFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulse effect
            Container(
              width: 56 + (16 * _controller.value),
              height: 56 + (16 * _controller.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (widget.backgroundColor ?? AppTheme.primaryColor)
                    .withOpacity(0.3 * (1 - _controller.value)),
              ),
            ),
            FloatingActionButton(
              onPressed: widget.onPressed,
              backgroundColor: widget.backgroundColor ?? AppTheme.primaryColor,
              child: Icon(widget.icon),
            ),
          ],
        );
      },
    );
  }
}

/// Gradient Border Container
class GradientBorderContainer extends StatelessWidget {
  final Widget child;
  final double borderWidth;
  final BorderRadius borderRadius;
  final Gradient gradient;
  final Color? backgroundColor;
  
  const GradientBorderContainer({
    super.key,
    required this.child,
    this.borderWidth = 2,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.gradient = AppTheme.primaryGradient,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: borderRadius,
      ),
      child: Container(
        margin: EdgeInsets.all(borderWidth),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(borderRadius.topLeft.x - borderWidth),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Parallax Card Widget
class ParallaxCard extends StatefulWidget {
  final Widget child;
  final double maxTilt;
  
  const ParallaxCard({
    super.key,
    required this.child,
    this.maxTilt = 0.05,
  });

  @override
  State<ParallaxCard> createState() => _ParallaxCardState();
}

class _ParallaxCardState extends State<ParallaxCard> {
  double _rotateX = 0;
  double _rotateY = 0;

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    setState(() {
      _rotateY = (details.localPosition.dx - size.width / 2) / size.width * widget.maxTilt;
      _rotateX = -(details.localPosition.dy - size.height / 2) / size.height * widget.maxTilt;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _rotateX = 0;
      _rotateY = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanUpdate: (d) => _onPanUpdate(d, constraints.biggest),
          onPanEnd: _onPanEnd,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 200),
            builder: (context, value, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(_rotateX)
                  ..rotateY(_rotateY),
                child: widget.child,
              );
            },
          ),
        );
      },
    );
  }
}

/// Animated Progress Indicator
class AnimatedProgressBar extends StatelessWidget {
  final double progress;
  final Color backgroundColor;
  final Gradient? gradient;
  final double height;
  final BorderRadius borderRadius;
  
  const AnimatedProgressBar({
    super.key,
    required this.progress,
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.gradient,
    this.height = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * progress.clamp(0, 1),
                decoration: BoxDecoration(
                  gradient: gradient ?? AppTheme.primaryGradient,
                  borderRadius: borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Confetti Animation Widget
class ConfettiWidget extends StatefulWidget {
  final bool isPlaying;
  final int numberOfParticles;
  
  const ConfettiWidget({
    super.key,
    this.isPlaying = false,
    this.numberOfParticles = 50,
  });

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late List<ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _initParticles();
  }

  void _initParticles() {
    final random = math.Random();
    _particles = List.generate(widget.numberOfParticles, (index) {
      return ConfettiParticle(
        x: random.nextDouble(),
        delay: random.nextDouble() * 2,
        speed: 0.5 + random.nextDouble() * 0.5,
        size: 6 + random.nextDouble() * 6,
        color: [
          AppTheme.primaryColor,
          AppTheme.secondaryColor,
          Colors.amber,
          Colors.green,
          Colors.blue,
          Colors.purple,
        ][random.nextInt(6)],
      );
    });

    _controllers = List.generate(widget.numberOfParticles, (index) {
      return AnimationController(
        duration: Duration(milliseconds: (2000 / _particles[index].speed).round()),
        vsync: this,
      );
    });

    _animations = List.generate(widget.numberOfParticles, (index) {
      return Tween<double>(begin: -0.1, end: 1.1).animate(
        CurvedAnimation(parent: _controllers[index], curve: Curves.easeIn),
      );
    });
  }

  @override
  void didUpdateWidget(ConfettiWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _playAnimation();
    }
  }

  void _playAnimation() {
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: (_particles[i].delay * 500).round()), () {
        if (mounted) {
          _controllers[i].forward(from: 0);
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPlaying) return const SizedBox.shrink();

    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: ConfettiPainter(
            particles: _particles,
            animations: _animations,
          ),
        ),
      ),
    );
  }
}

class ConfettiParticle {
  final double x;
  final double delay;
  final double speed;
  final double size;
  final Color color;

  ConfettiParticle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.color,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final List<Animation<double>> animations;

  ConfettiPainter({required this.particles, required this.animations})
      : super(repaint: Listenable.merge(animations));

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];
      final animation = animations[i];
      
      if (animation.value < 0 || animation.value > 1) continue;

      final paint = Paint()..color = particle.color;
      final x = particle.x * size.width;
      final y = animation.value * size.height;
      
      canvas.drawCircle(
        Offset(x, y),
        particle.size / 2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Scrolling Banner Widget
class ScrollingBanner extends StatefulWidget {
  final List<String> items;
  final TextStyle? style;
  final Duration speed;
  
  const ScrollingBanner({
    super.key,
    required this.items,
    this.style,
    this.speed = const Duration(seconds: 30),
  });

  @override
  State<ScrollingBanner> createState() => _ScrollingBannerState();
}

class _ScrollingBannerState extends State<ScrollingBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.speed, vsync: this);
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.items.join(' • ');
    
    return ClipRect(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return FractionalTranslation(
            translation: Offset(-_animation.value, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(text, style: widget.style),
                const SizedBox(width: 50),
                Text(text, style: widget.style),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Typing Animation Text
class TypingText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration typingSpeed;
  final Duration startDelay;
  
  const TypingText({
    super.key,
    required this.text,
    this.style,
    this.typingSpeed = const Duration(milliseconds: 50),
    this.startDelay = Duration.zero,
  });

  @override
  State<TypingText> createState() => _TypingTextState();
}

class _TypingTextState extends State<TypingText> {
  String _displayText = '';
  int _currentIndex = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.startDelay, _startTyping);
  }

  void _startTyping() {
    if (!mounted) return;
    setState(() => _started = true);
    _typeNextCharacter();
  }

  void _typeNextCharacter() {
    if (!mounted || _currentIndex >= widget.text.length) return;
    
    Future.delayed(widget.typingSpeed, () {
      if (!mounted) return;
      setState(() {
        _displayText = widget.text.substring(0, _currentIndex + 1);
        _currentIndex++;
      });
      _typeNextCharacter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayText,
      style: widget.style,
    );
  }
}

/// Morphing Card (For OpenContainer-like effects without the package)
class MorphingCard extends StatefulWidget {
  final Widget closedWidget;
  final Widget openWidget;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  
  const MorphingCard({
    super.key,
    required this.closedWidget,
    required this.openWidget,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  State<MorphingCard> createState() => _MorphingCardState();
}

class _MorphingCardState extends State<MorphingCard> {
  void _openCard() {
    widget.onTap?.call();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => widget.openWidget,
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openCard,
      child: Hero(
        tag: widget.hashCode,
        child: Material(
          color: Colors.white,
          borderRadius: widget.borderRadius,
          elevation: 2,
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: widget.closedWidget,
          ),
        ),
      ),
    );
  }
}

/// Animated List Item
class AnimatedListItem extends StatelessWidget {
  final Widget child;
  final int index;
  final Animation<double> animation;
  
  const AnimatedListItem({
    super.key,
    required this.child,
    required this.index,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.5, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      )),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }
}

/// Wave Animation Background
class WaveBackground extends StatefulWidget {
  final Color color;
  final double height;
  
  const WaveBackground({
    super.key,
    this.color = const Color(0xFFCE1E3C),
    this.height = 200,
  });

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: WavePainter(
            color: widget.color,
            animation: _controller.value,
          ),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  final Color color;
  final double animation;

  WavePainter({required this.color, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.7);

    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height * 0.7 +
            math.sin((i / size.width * 2 * math.pi) + (animation * 2 * math.pi)) * 20,
      );
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Second wave
    final paint2 = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, size.height * 0.8);

    for (double i = 0; i <= size.width; i++) {
      path2.lineTo(
        i,
        size.height * 0.8 +
            math.sin((i / size.width * 2 * math.pi) + (animation * 2 * math.pi) + 1) * 15,
      );
    }

    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
