import 'package:flutter/material.dart';
import 'dart:math' as math;

class CharacterWidget extends StatefulWidget {
  final double size;
  final CharacterAnimationType animationType;

  const CharacterWidget({
    super.key,
    this.size = 120,
    this.animationType = CharacterAnimationType.idle,
  });

  @override
  State<CharacterWidget> createState() => _CharacterWidgetState();
}

enum CharacterAnimationType {
  idle,
  wave,
  bounce,
  celebration,
}

class _CharacterWidgetState extends State<CharacterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _getDuration(),
    );

    switch (widget.animationType) {
      case CharacterAnimationType.wave:
        _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        );
        _controller.repeat(reverse: true);
        break;
      case CharacterAnimationType.bounce:
        _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
        );
        _controller.forward();
        break;
      case CharacterAnimationType.celebration:
        _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        );
        _controller.repeat();
        break;
      case CharacterAnimationType.idle:
        _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        );
        _controller.repeat(reverse: true);
        break;
    }
  }

  Duration _getDuration() {
    switch (widget.animationType) {
      case CharacterAnimationType.wave:
        return const Duration(milliseconds: 800);
      case CharacterAnimationType.bounce:
        return const Duration(milliseconds: 600);
      case CharacterAnimationType.celebration:
        return const Duration(milliseconds: 1000);
      case CharacterAnimationType.idle:
        return const Duration(seconds: 2);
    }
  }

  @override
  void didUpdateWidget(CharacterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationType != widget.animationType) {
      _controller.duration = _getDuration();
      _controller.reset();
      _controller.forward();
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
      animation: _animation,
      builder: (context, child) {
        double offsetY = 0;
        double rotation = 0;
        double scale = 1.0;

        switch (widget.animationType) {
          case CharacterAnimationType.wave:
            rotation = math.sin(_animation.value * math.pi * 2) * 0.2;
            break;
          case CharacterAnimationType.bounce:
            offsetY = -20 * (1 - _animation.value);
            scale = 1.0 + 0.1 * (1 - _animation.value);
            break;
          case CharacterAnimationType.celebration:
            offsetY = -10 * math.sin(_animation.value * math.pi * 4);
            rotation = math.sin(_animation.value * math.pi * 2) * 0.3;
            scale = 1.0 + 0.1 * math.sin(_animation.value * math.pi * 2);
            break;
          case CharacterAnimationType.idle:
            offsetY = 5 * math.sin(_animation.value * math.pi * 2);
            break;
        }

        return Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              child: _buildDolphin(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDolphin() {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0xFF4A90E2),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dolphin body
          CustomPaint(
            size: Size(widget.size, widget.size),
            painter: DolphinPainter(),
          ),
          // Face
          Positioned(
            top: widget.size * 0.3,
            child: Container(
              width: widget.size * 0.3,
              height: widget.size * 0.2,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: widget.size * 0.15,
                  height: widget.size * 0.15,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DolphinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A90E2)
      ..style = PaintingStyle.fill;

    // Simple dolphin shape
    final path = Path();
    path.addOval(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);

    // Inner tube (red and white stripes)
    final tubePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    for (int i = 0; i < 3; i++) {
      tubePaint.color = i % 2 == 0 ? Colors.red : Colors.white;
      canvas.drawArc(
        Rect.fromLTWH(size.width * 0.2, size.height * 0.4, size.width * 0.6, size.height * 0.3),
        -3.14,
        3.14,
        false,
        tubePaint,
      );
    }
  }

  @override
  bool shouldRepaint(DolphinPainter oldDelegate) => false;
}

