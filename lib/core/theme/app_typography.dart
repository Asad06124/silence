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
  final double? fontSize; // Optional font size override
  final bool isBold; // Optional bold toggle
  final TextStyle? style; // Made optional with default

  const HeadingText(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.fontSize,
    this.isBold = true,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: style ?? TextStyle(
        fontFamily: 'Inter',
        fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
        fontStyle: FontStyle.normal,
        fontSize: fontSize?.sp ?? responsiveFontSize(30, tablet: 28, web: 32),
        height: 36 / 30, // line-height = 36px / font-size = 30px
        letterSpacing: 0,
        color: color ?? AppTextStyles.heading.color,
      ),
    );
  }

  // Placeholder for responsiveFontSize (implement if not defined)
  double responsiveFontSize(double base, {double tablet = 0, double web = 0}) {
    return base.sp; // Adjust logic based on your implementation
  }
}
class BodyText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final double? fontSize;
  final bool isBold;
  final TextStyle? style; // ✅ restore style support

  const BodyText(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.fontSize,
    this.isBold = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle = TextStyle(
      fontFamily: 'Inter',
      fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
      fontStyle: FontStyle.normal,
      fontSize: fontSize?.sp ?? responsiveFontSize(16, tablet: 15, web: 16),
      height: 26 / 16,
      letterSpacing: 0,
      color: color ?? AppTextStyles.body.color,
    );

    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: style?.merge(defaultStyle) ?? defaultStyle, // ✅ merge with default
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
      style: AppTextStyles.body.copyWith(
        color: color ?? AppTextStyles.body.color,
        fontSize: fontSize != null
            ? fontSize!.sp
            : responsiveFontSize(18, tablet: 19, web: 20),
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

/// ✅ New ButtonText Widget (Urbanist Bold 18px / 24px)
class ButtonText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;

  const ButtonText(
    this.text, {
    super.key,
    this.align,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: TextStyle(
        fontFamily: 'Urbanist',
        fontWeight: FontWeight.w500, // Bold
        fontStyle: FontStyle.normal,
        fontSize: responsiveFontSize(18, tablet: 17, web: 18),
        height: 24 / 18, // line-height = 24px / font-size = 18px
        letterSpacing: 0,
        color: color ?? AppTextStyles.body.color,
      ),
    );
  }
}
