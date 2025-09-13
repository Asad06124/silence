// core/theme/app_typography.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_text_styles.dart';

double responsiveFontSize(double mobile, {double? tablet, double? web}) {
  final screenWidth = ScreenUtil().screenWidth;
  if (screenWidth >= 1100) return (web ?? tablet ?? mobile).sp;
  if (screenWidth >= 600) return (tablet ?? mobile).sp;
  return mobile.sp;
}

class HeadingText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final double? fontSize; // Optional font size
  final bool isBold; // Optional bold toggle

  const HeadingText(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.fontSize,
    this.isBold = true, // default bold
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: AppTextStyles.heading.copyWith(
        color: color ?? AppTextStyles.heading.color,
        fontSize: fontSize != null
            ? fontSize!.sp // if custom size given, use it
            : responsiveFontSize(23, tablet: 22, web: 24), // default size
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}


class BodyText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final TextStyle? style; // Added style parameter

  const BodyText(this.text, {super.key, this.align, this.color, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: style?.copyWith(
        color: color ?? AppTextStyles.body.color,
        fontSize: style?.fontSize ?? responsiveFontSize(14, tablet: 15, web: 16),
      ) ?? AppTextStyles.body.copyWith(
        color: color ?? AppTextStyles.body.color,
        fontSize: responsiveFontSize(14, tablet: 15, web: 16),
      ),
    );
  }
}

// New SubHeadingText Widget
class SubHeadingText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final double? fontSize; // Optional font size
  final bool isBold; // Optional bold toggle, defaults to true

  const SubHeadingText(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.fontSize,
    this.isBold = true,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: AppTextStyles.body.copyWith( // Base style from body, customizable
        color: color ?? AppTextStyles.body.color,
        fontSize: fontSize != null
            ? fontSize!.sp // Use custom size if provided
            : responsiveFontSize(18, tablet: 19, web: 20), // Default size
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal, // Bold by default
      ),
    );
  }
}