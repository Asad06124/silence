// presentation/auth/view/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 100.h),
                // Logo/Image (PNG for the speech bubble with hand)
                Image.asset(
                  'assets/images/login_illustration.png',
                  width: 200.w,
                  height: 150.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 30.h),
                // Title
                HeadingText(
                  'Let’s Get Started!',
                  color: AppColors.textPrimary,
                ),
                SizedBox(height: 10.h),
                // Subtitle
                BodyText(
                  'Please enter your phone number. You will receive a code on this number.',
                  align: TextAlign.center,
                  color: AppColors.textPrimary,
                ),
                SizedBox(height: 40.h),
                // Phone Input
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: TextField(
                    keyboardType: TextInputType.phone,
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset('assets/us_flag.svg', width: 20.w, height: 20.h),
                          SizedBox(width: 10.w),
                          Text('+1', style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                      hintText: 'Phone Number',
                      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.secondary.withOpacity(0.2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                // Send Code Button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: ElevatedButton(
                    onPressed: () => Get.toNamed('/otp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 50.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                      minimumSize: Size(double.infinity, 50.h),
                    ),
                    child: BodyText('Send Code', color: AppColors.primary),
                  ),
                ),
                SizedBox(height: 50.h),
              ],
            ),
          );
        },
      ),
    );
  }
}