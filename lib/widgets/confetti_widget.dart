import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiController {
  final List<VoidCallback> _listeners = [];
  
  void play() {
    for (var listener in _listeners) {
      listener();
    }
  }
  
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }
  
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }
  
  void dispose() {
    _listeners.clear();
  }
}

class ConfettiWidget extends StatefulWidget {
  final ConfettiController controller;
  final Widget child;
  
  const ConfettiWidget({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget>
    with TickerProviderStateMixin {
  final List<ConfettiPiece> _confetti = [];
  final Random _random = Random();
  Timer? _timer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_startConfetti);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_startConfetti);
    _timer?.cancel();
    super.dispose();
  }

  void _startConfetti() {
    if (_isPlaying) return;
    
    setState(() {
      _isPlaying = true;
      _confetti.clear();
      
      // Generate confetti pieces
      for (int i = 0; i < 100; i++) {
        _confetti.add(ConfettiPiece(
          x: _random.nextDouble(),
          y: -0.1 - (_random.nextDouble() * 0.3),
          size: _random.nextDouble() * 12 + 6,
          color: _getRandomColor(),
          speedX: (_random.nextDouble() - 0.5) * 0.02,
          speedY: _random.nextDouble() * 0.015 + 0.008,
          rotation: _random.nextDouble() * 360,
          rotationSpeed: (_random.nextDouble() - 0.5) * 10,
          shape: ConfettiShape.values[_random.nextInt(ConfettiShape.values.length)],
        ));
      }
    });

    // Animate confetti
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        bool allDone = true;
        for (var piece in _confetti) {
          piece.y += piece.speedY;
          piece.x += piece.speedX;
          piece.rotation += piece.rotationSpeed;
          piece.speedX *= 0.99;
          piece.speedY += 0.0003; // gravity
          
          if (piece.y < 1.2) {
            allDone = false;
          }
        }
        
        if (allDone) {
          timer.cancel();
          _isPlaying = false;
          _confetti.clear();
        }
      });
    });
  }

  Color _getRandomColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
      Colors.pink,
      Colors.cyan,
      Colors.amber,
      Colors.teal,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isPlaying)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: ConfettiPainter(_confetti),
              ),
            ),
          ),
      ],
    );
  }
}

enum ConfettiShape { circle, square, rectangle, star }

class ConfettiPiece {
  double x;
  double y;
  double size;
  Color color;
  double speedX;
  double speedY;
  double rotation;
  double rotationSpeed;
  ConfettiShape shape;

  ConfettiPiece({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.speedX,
    required this.speedY,
    required this.rotation,
    required this.rotationSpeed,
    required this.shape,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiPiece> confetti;

  ConfettiPainter(this.confetti);

  @override
  void paint(Canvas canvas, Size size) {
    for (var piece in confetti) {
      final paint = Paint()
        ..color = piece.color
        ..style = PaintingStyle.fill;

      final x = piece.x * size.width;
      final y = piece.y * size.height;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(piece.rotation * pi / 180);

      switch (piece.shape) {
        case ConfettiShape.circle:
          canvas.drawCircle(Offset.zero, piece.size / 2, paint);
          break;
        case ConfettiShape.square:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size,
            ),
            paint,
          );
          break;
        case ConfettiShape.rectangle:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * 0.5,
            ),
            paint,
          );
          break;
        case ConfettiShape.star:
          _drawStar(canvas, piece.size / 2, paint);
          break;
      }

      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    final innerRadius = radius * 0.4;
    
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 72 - 90) * pi / 180;
      final innerAngle = ((i * 72) + 36 - 90) * pi / 180;
      
      if (i == 0) {
        path.moveTo(
          cos(outerAngle) * radius,
          sin(outerAngle) * radius,
        );
      } else {
        path.lineTo(
          cos(outerAngle) * radius,
          sin(outerAngle) * radius,
        );
      }
      
      path.lineTo(
        cos(innerAngle) * innerRadius,
        sin(innerAngle) * innerRadius,
      );
    }
    
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}