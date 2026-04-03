import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DottedCircularIndicator extends StatefulWidget {
  final Color color;
  final double size;
  final double dotRadius;
  final int dotCount;

  const DottedCircularIndicator({
    super.key,
    required this.color,
    this.size = 50.0,
    this.dotRadius = 4.0,
    this.dotCount = 8,
  });

  @override
  State<DottedCircularIndicator> createState() => _DottedCircularIndicatorState();
}

class _DottedCircularIndicatorState extends State<DottedCircularIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // Slow rotation
    )..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    print('Animation duration set to: ${_controller.duration}'); // Debug print
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size.w,
      height: widget.size.h,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return CustomPaint(
            painter: _DottedCirclePainter(
              color: widget.color,
              dotRadius: widget.dotRadius,
              dotCount: widget.dotCount,
              progress: _animation.value,
            ),
          );
        },
      ),
    );
  }
}

class _DottedCirclePainter extends CustomPainter {
  final Color color;
  final double dotRadius;
  final int dotCount;
  final double progress;

  _DottedCirclePainter({
    required this.color,
    required this.dotRadius,
    required this.dotCount,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - dotRadius;

    final angleStep = 2 * 3.14159 / dotCount;
    const breakAngleStart = -3.14159 / 2; // Top center (90 degrees or π/2 radians)
    const breakAngleEnd = -3.14159 / 2 + 0.5; // Small range for break (adjust as needed)

    for (int i = 0; i < dotCount; i++) {
      final baseAngle = i * angleStep;
      final angle = baseAngle + progress * 2 * 3.14159; // Rotate based on progress

      // Skip dots in the break range (top center)
      if (angle >= breakAngleStart && angle <= breakAngleEnd) {
        continue;
      }

      // Calculate opacity based on position (fade from tail)
      // Tail is where progress + i is near 0 (end of cycle)
      final relativePosition = (angle / (2 * 3.14159) + progress) % 1.0;
      final opacity = 1.0 - relativePosition.clamp(0.0, 1.0); // Fade from 1.0 to 0.0

      paint.color = color.withOpacity(opacity);

      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedCirclePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}