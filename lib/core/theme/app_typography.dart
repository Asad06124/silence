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

  const HeadingText(this.text, {super.key, this.align, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: AppTextStyles.heading.copyWith(
        color: color ?? AppTextStyles.heading.color,
        fontSize: responsiveFontSize(20, tablet: 22, web: 24),
      ),
    );
  }
}

class BodyText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;

  const BodyText(this.text, {super.key, this.align, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.center,
      style: AppTextStyles.body.copyWith(
        color: color ?? AppTextStyles.body.color,
        fontSize: responsiveFontSize(14, tablet: 15, web: 16),
      ),
    );
  }
}
