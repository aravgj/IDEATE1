import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  
  const AnimatedBackground({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFF1a237e), // Indigo 900
      Color(0xFF4a148c), // Purple 900
      Color(0xFF311b92), // Deep Purple 900
    ],
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);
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
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(widget.colors[0], widget.colors[1], _controller.value)!,
                Color.lerp(widget.colors[1], widget.colors[2], _controller.value)!,
                Color.lerp(widget.colors[2], widget.colors[0], _controller.value)!,
              ],
            ),
          ),
          child: child,
        );
      },
      child: Stack(
        children: [
          const FloatingStars(),
          widget.child,
        ],
      ),
    );
  }
}

// ===== FLOATING STARS =====
class FloatingStars extends StatefulWidget {
  const FloatingStars({super.key});

  @override
  State<FloatingStars> createState() => _FloatingStarsState();
}

class _FloatingStarsState extends State<FloatingStars>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  final List<Star> stars = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    
    // Create stars
    for (int i = 0; i < 50; i++) {
      stars.add(Star(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 3 + 1,
        speed: random.nextDouble() * 0.2 + 0.05,
        opacity: random.nextDouble() * 0.5 + 0.2,
        twinkleSpeed: random.nextDouble() * 2 + 1,
      ));
    }
    
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
    
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          for (var star in stars) {
            // Move up slowly
            star.y -= star.speed * 0.005;
            
            // Gentle horizontal sway
            star.x += sin(star.y * 10 + star.twinkleSpeed) * 0.001;
            
            // Twinkle effect
            star.currentOpacity = star.opacity * 
                (0.5 + 0.5 * sin(_controller.value * pi * 2 * star.twinkleSpeed));
            
            // Reset when off screen
            if (star.y < -0.05) {
              star.y = 1.05;
              star.x = random.nextDouble();
            }
            
            // Wrap horizontally
            if (star.x < 0) star.x = 1;
            if (star.x > 1) star.x = 0;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: StarPainter(stars),
      size: Size.infinite,
    );
  }
}

class Star {
  double x;
  double y;
  double size;
  double speed;
  double opacity;
  double twinkleSpeed;
  double currentOpacity;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.twinkleSpeed,
  }) : currentOpacity = opacity;
}

class StarPainter extends CustomPainter {
  final List<Star> stars;

  StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    for (var star in stars) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(star.currentOpacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}