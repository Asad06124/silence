import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
  final double? fontSize;
  final bool isBold;
  final TextStyle? style;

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
        height: 36 / 30,
        letterSpacing: 0,
        color: color ?? AppTextStyles.heading.color,
      ),
    );
  }
}

class AppTypography {
  static final TextStyle chatNameTextStyle = GoogleFonts.poppins(
    fontWeight: FontWeight.w600,
    fontSize: 18.33.sp,
    height: 1.0,
    letterSpacing: 0.0,
  );

  static final TextStyle unreadMessageTextStyle = GoogleFonts.poppins(
    fontWeight: FontWeight.w700,
    fontSize: 16.04.sp,
    height: 1.0,
    letterSpacing: 0.0,
  );
}
class BodyText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final double? fontSize;
  final bool isBold;
  final TextStyle? style;
  final int? maxLines; // Added
  final TextOverflow? overflow; // Added

  const BodyText(
    this.text, {
    super.key,
    this.align,
    this.color,
    this.fontSize,
    this.isBold = false,
    this.style,
    this.maxLines, // Added
    this.overflow, // Added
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
      maxLines: maxLines, // Passed to Text widget
      overflow: overflow, // Passed to Text widget
      style: style?.merge(defaultStyle) ?? defaultStyle,
    );
  }
}

class SubHeadingText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;
  final double? fontSize;
  final bool isBold;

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
        fontWeight: FontWeight.w500,
        fontStyle: FontStyle.normal,
        fontSize: responsiveFontSize(18, tablet: 17, web: 18),
        height: 24 / 18,
        letterSpacing: 0,
        color: color ?? AppTextStyles.body.color,
      ),
    );
  }
}

class ChatTypography extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final bool isUnread;
  final bool isTyping;

  const ChatTypography({
    super.key,
    required this.text,
    required this.fontSize,
    required this.fontWeight,
    required this.color,
    this.isUnread = false,
    this.isTyping = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: fontSize.sp,
        fontWeight: fontWeight,
        color: color,
        height: 1.0, // Line-height 100%
        letterSpacing: 0.0, // Letter-spacing 0%
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class HeadingDm20 extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;

  const HeadingDm20(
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
        fontFamily: 'DM Sans',
        fontWeight: FontWeight.w600, // SemiBold
        fontStyle: FontStyle.normal,
        fontSize: 20.sp,
        height: 1.0, // line-height 100%
        letterSpacing: 0.0,
        color: color ?? const Color(0xFF181E22),
      ),
    );
  }
}

class SubHeadingDm16 extends StatelessWidget {
  final String text;
  final TextAlign? align;
  final Color? color;

  const SubHeadingDm16(
    this.text, {
    super.key,
    this.align,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align ?? TextAlign.start,
      style: TextStyle(
        fontFamily: 'DM Sans',
        fontWeight: FontWeight.w500, // Medium
        fontStyle: FontStyle.normal,
        fontSize: 16.sp,
        height: 1.4, // 140% line-height
        letterSpacing: 0.0,
        color: color ?? const Color(0xFF000000),
      ),
    );
  }
}
