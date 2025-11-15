import 'package:flutter/material.dart';
import 'dart:math' as math;

class BubbleBackground extends StatefulWidget {
  final Widget child;
  final int bubbleCount;

  const BubbleBackground({
    super.key,
    required this.child,
    this.bubbleCount = 15,
  });

  @override
  State<BubbleBackground> createState() => _BubbleBackgroundState();
}

class _BubbleBackgroundState extends State<BubbleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Bubble> _bubbles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Generate random bubbles
    final random = math.Random();
    for (int i = 0; i < widget.bubbleCount; i++) {
      _bubbles.add(Bubble(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: 30 + random.nextDouble() * 80,
        speed: 0.2 + random.nextDouble() * 0.3,
        opacity: 0.1 + random.nextDouble() * 0.2,
      ));
    }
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
          painter: BubblePainter(
            bubbles: _bubbles,
            progress: _controller.value,
          ),
          child: widget.child,
        );
      },
    );
  }
}

class Bubble {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;

  Bubble({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double progress;

  BubblePainter({
    required this.bubbles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.3);

    for (var bubble in bubbles) {
      final y = (bubble.y + progress * bubble.speed) % 1.2;
      final x = bubble.x + math.sin(progress * 2 * math.pi + bubble.x * 10) * 0.02;

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        bubble.size,
        paint..color = Colors.white.withOpacity(bubble.opacity),
      );
    }
  }

  @override
  bool shouldRepaint(BubblePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

