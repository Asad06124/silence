import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key});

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
                      easy.tr('onboarding1_title'),
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: BodyText(
                        easy.tr('onboarding1_subtitle'),
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              /// Bottom part
              SizedBox(height: 40.h),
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
