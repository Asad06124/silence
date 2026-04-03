import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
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
                      easy.tr('onboarding2_title'),
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: BodyText(
                        easy.tr('onboarding2_subtitle'),
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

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

                    /// Circular button
                    IconButton(
                      onPressed: () => Get.toNamed('/onboarding3'),
                      padding: EdgeInsets.zero,
                      icon: CircleAvatar(
                        radius: 28.r,
                        backgroundColor: Colors.white,
                        child: Center(
                          child: Icon(
                            Icons.chevron_right,
                            size: 40.sp,
                            color: AppColors.primary,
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
