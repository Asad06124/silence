import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class OnboardingScreen3 extends StatelessWidget {
  const OnboardingScreen3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Image
              SizedBox(height: 100.h),
              Center(
                child: Image.asset(
                  'assets/images/onboarding_three.png',
                  width: 250.w,
                  height: 240.h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 60.h),

              /// Text Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    HeadingText(
                      'Empower Your Voice',
                      color: AppColors.textPrimary,
                      isBold: true,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: BodyText(
                        ' Ready to start your journey? Set up your profile and begin connecting with the world around you.',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 100.h),

              /// Bottom Row with dots + button
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// Dot indicators (third dot active)
                    Row(
                      children: List.generate(
                        3,
                        (index) => Container(
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == 2
                                ? AppColors.textPrimary
                                : AppColors.textSecondary.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),

                    /// Circular PNG Button (Get Started)
                    IconButton(
                      onPressed: () {
                        // TODO: Navigate to home/auth flow
                        Get.offAllNamed('/login');
                      },
                      padding: EdgeInsets.zero,
                      icon: SvgPicture.asset(
                        'assets/icons/getstarted_button.svg',
                        width: 60.w,
                        height: 60.h,
                        fit: BoxFit.contain,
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
