import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class OnboardingScreen2 extends StatelessWidget {
  const OnboardingScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        // Wrap the entire column in a SingleChildScrollView to prevent overflow
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Image
              SizedBox(height: 100.h),
              Center(
                child: Image.asset(
                  'assets/images/onboarding_two.png', // onboarding 2 image
                  width: 290.w,
                  height: 280.h,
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
                      'Join Our Community',
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: BodyText(
                        'Connect with thousands of deaf and mute individuals. Share stories, learn together, and build lasting friendships.',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Replaced the Spacer with a SizedBox
              SizedBox(height: 40.h),

              /// Bottom Row with dots + button
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// Dot indicators (second dot active)
                    Row(
                      children: List.generate(
                        3,
                        (index) => Container(
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == 1
                                ? AppColors.textPrimary // highlight second dot
                                : AppColors.textSecondary.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),

                    /// Circular PNG Button
                 IconButton(
  onPressed: () => Get.toNamed('/onboarding3'),
  padding: EdgeInsets.zero,
  icon: CircleAvatar(
    radius: 28.r, // Half of 56w/56h to create a 56x56 circle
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
