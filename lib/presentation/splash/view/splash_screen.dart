import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // Purple background
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SVG Logo
                SvgPicture.asset(
                  'assets/icons/silence_logo.svg', // Replace with your SVG path
                  width: 150.w,
                  height: 150.h,
                  colorFilter: const ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn), // Optional: tint if needed
                ),
                SizedBox(height: 20.h),
                // App Name
                HeadingText(
                  'Silence',
                  align: TextAlign.center,
                  color: AppColors.textPrimary,
                ),
                SizedBox(height: 40.h),
                // Loading Indicator
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textPrimary),
                ),
                SizedBox(height: 20.h),
                // Version
                BodyText(
                  'Version 1.0.1',
                  align: TextAlign.center,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}