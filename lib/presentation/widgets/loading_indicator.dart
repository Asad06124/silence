import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';

class AppLoader extends StatefulWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const AppLoader({
    super.key,
    this.size = 60, // ✅ Bigger default size
    this.color,
    this.strokeWidth = 6,
  });

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _sweep;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _rotation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _sweep = Tween<double>(begin: 0.6, end: 2.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutCubicEmphasized,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: widget.size.h,
        width: widget.size.w,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            return CustomPaint(
              painter: _GlowArcPainter(
                color: widget.color ?? AppColors.primary,
                strokeWidth: widget.strokeWidth,
                rotation: _rotation.value,
                sweep: _sweep.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GlowArcPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double rotation;
  final double sweep;

  _GlowArcPainter({
    required this.color,
    required this.strokeWidth,
    required this.rotation,
    required this.sweep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = strokeWidth + 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          color.withOpacity(0.0),
          color.withOpacity(0.3),
          color,
          color.withOpacity(0.3),
          color.withOpacity(0.0),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        startAngle: 0,
        endAngle: math.pi * 2,
      ).createShader(Offset.zero & size)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Offset.zero & size;
    final startAngle = rotation;
    final sweepAngle = sweep;

    final arcBounds = rect.deflate(strokeWidth / 2);

    canvas.drawArc(arcBounds, startAngle, sweepAngle, false, glowPaint);
    canvas.drawArc(arcBounds, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(_GlowArcPainter oldDelegate) => true;
}
