import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';

/// 🔹 A smooth circular loading indicator for the whole app.
/// Usage: `const AppLoader()`
class AppLoader extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const AppLoader({
    super.key,
    this.size = 45,
    this.color,
    this.strokeWidth = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size.h,
        width: size.w,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(seconds: 1),
          curve: Curves.easeInOutCubic,
          builder: (context, value, child) {
            return Transform.rotate(
              angle: value * 6.3, // smooth rotation
              child: CustomPaint(
                painter: _ArcPainter(
                  color: color ?? AppColors.primary,
                  strokeWidth: strokeWidth,
                ),
              ),
            );
          },
          onEnd: () {},
        ),
      ),
    );
  }
}

/// 🔸 Custom painter for stylish arc
class _ArcPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _ArcPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Offset.zero & size;
    const startAngle = -0.5; // stylish start
    const sweepAngle = 3.8; // open arc
    canvas.drawArc(rect.deflate(strokeWidth / 2), startAngle, sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}
