import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

            const Spacer(),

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
                    icon: Image.asset(
                      'assets/images/button.png', // <-- use your PNG path
                      width: 80.w,
                      height: 80.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
