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
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              Expanded(
                flex: 2,
                child: SvgPicture.asset('assets/onboarding_1_illustration.svg', width: double.infinity, height: 300.h, fit: BoxFit.contain),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      HeadingText('Break Communication Barriers', color: AppColors.textPrimary),
                      SizedBox(height: 20.h),
                      BodyText(
                        'Transform sign language into text and speech instantly. Your voice matters, and we make it heard.',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: ElevatedButton(
                  onPressed: () => Get.toNamed('/onboarding2'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    padding: EdgeInsets.symmetric(vertical: 15.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  ),
                  child: BodyText('Next', color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}