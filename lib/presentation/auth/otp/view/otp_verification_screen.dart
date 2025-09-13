// presentation/auth/view/otp_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              SizedBox(height: 50.h),
              // Back Icon
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: SvgPicture.asset('assets/back_icon.svg', width: 24.w, height: 24.h),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Title
                      HeadingText(
                        'Phone Verification',
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(height: 10.h),
                      // Subtitle
                      BodyText(
                        'Enter verification code sent on your phone',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(height: 40.h),
                      // OTP Input Fields (4 digits)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildOtpField(),
                          _buildOtpField(),
                          _buildOtpField(),
                          _buildOtpField(),
                        ],
                      ),
                      SizedBox(height: 30.h),
                      // Verify Button
                      ElevatedButton(
                        onPressed: () => Get.toNamed('/create-account'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.textPrimary,
                          padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 50.w),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          minimumSize: Size(double.infinity, 50.h),
                        ),
                        child: BodyText('Verify', color: AppColors.primary),
                      ),
                      SizedBox(height: 20.h),
                      // Didn't receive? Link
                      GestureDetector(
                        onTap: () {},
                        child: BodyText(
                          "Didn't receive?",
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOtpField() {
    return SizedBox(
      width: 50.w,
      height: 60.h,
      child: TextField(
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: AppTextStyles.heading.copyWith(fontSize: 20.sp),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.secondary.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
        ),
        maxLength: 1,
      ),
    );
  }
}