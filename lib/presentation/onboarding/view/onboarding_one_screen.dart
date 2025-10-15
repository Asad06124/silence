import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        // Wrap the entire column in a SingleChildScrollView to prevent pixel overflow
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Image
              SizedBox(height: 100.h),
              Center(
                child: Image.asset(
                  'assets/images/onboarding_one.png',
                  width: 250.w,
                  height: 240.h,
                  fit: BoxFit.contain,
                ),
              ),

              /// Space between image and text
              SizedBox(height: 60.h),

              /// Text Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    HeadingText(
                      'Break Communication Barriers',
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: BodyText(
                        'Transform sign language into text and speech instantly. Your voice matters, and we make it heard.',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              /// This SizedBox replaces the Spacer to work with SingleChildScrollView
              SizedBox(height: 40.h),

              /// Bottom Row with dots + button
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                        3,
                        (index) => Container(
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == 0
                                ? AppColors.textPrimary
                                : AppColors.textSecondary.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.toNamed('/onboarding2'),
                      padding: EdgeInsets.zero,
                      icon: CircleAvatar(
                        radius:
                            28.r, // Half of 56w/56h to create a 56x56 circle
                        backgroundColor: Colors.white,
                        child: Center(
                          child: Icon(
                            Icons.chevron_right, // Use >-like icon
                            size: 40.sp, // Adjust size to fit within the circle
                            color: AppColors.primary, // Use primary color
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
