// presentation/auth/view/otp_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 50.h),

                /// Back Icon
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: IconButton(
                    icon: SvgPicture.asset(
                      'assets/icons/arrow.svg',
                      width: 28.w,
                      height: 28.h,
                      color: Colors.white, // force the icon to white
                    ),
                    onPressed: () => Get.back(),
                  ),
                ),

                /// Title (100px below back icon)
                SizedBox(height: 40.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: HeadingText(
                    'Phone Verification',
                    align: TextAlign.left,
                    color: AppColors.textPrimary,
                  ),
                ),

                SizedBox(height: 10.h),

                /// Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: BodyText(
                    'Enter the verification code we just sent on your Phone Number +1230******722.',
                    align: TextAlign.left,
                    color: AppColors.textPrimary,
                  ),
                ),

                SizedBox(height: 40.h),

                /// OTP Input Fields (6 digits)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) => _buildOtpField()),
                  ),
                ),

                SizedBox(height: 60.h),

                /// Verify Button (CustomButton)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: CustomButton(
                    text: "Verify",
                    onPressed: () => Get.toNamed('/createAccount'),
                    // backgroundColor: AppColors.textPrimary,
                    textColor: AppColors.textDark,
                  ),
                ),

                SizedBox(height: 50.h),

                /// Didn't receive? Resend
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Didn’t receive code? ",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.sp,
                            color: AppColors.secondary,
                          ),
                        ),
                        TextSpan(
                          text: "Resend",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFF4AE13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 40.h),
              ],
            ),
          );
        },
      ),
    );
  }

  /// OTP Field Builder
  Widget _buildOtpField() {
    return SizedBox(
      width: 45.w,
      height: 55.h,
      child: TextField(
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: AppTextStyles.heading.copyWith(
          fontSize: 20.sp,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: "", // hide maxLength counter
          filled: true,
          fillColor: AppColors.secondary, // ✅ Secondary color
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r), // slightly rounded
            borderSide: BorderSide.none,
          ),
        ),
        maxLength: 1,
      ),
    );
  }
}
