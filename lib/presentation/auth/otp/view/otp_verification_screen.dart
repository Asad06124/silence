import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late List<TextEditingController> _otpControllers;
  late List<FocusNode> _otpFocusNodes;

  @override
  void initState() {
    super.initState();
    _otpControllers = List.generate(6, (index) => TextEditingController());
    _otpFocusNodes = List.generate(6, (index) => FocusNode());
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  /// OTP Field Builder
  Widget _buildOtpField(int index, BuildContext context) {
    return SizedBox(
      width: 45.w,
      height: 55.h,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Center(
          child: TextField(
            controller: _otpControllers[index],
            focusNode: _otpFocusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              LengthLimitingTextInputFormatter(1),
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: AppTextStyles.heading.copyWith(
              fontSize: 20.sp,
              color: AppColors.textDark,
            ),
            onChanged: (value) {
              if (value.length == 1) {
                if (index < 5) {
                  _otpFocusNodes[index + 1].requestFocus();
                } else {
                  _otpFocusNodes[index].unfocus();
                }
              } else if (value.isEmpty) {
                if (index > 0) {
                  _otpFocusNodes[index - 1].requestFocus();
                }
              }
            },
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              counterText: "",
              border: InputBorder.none,
              fillColor:
                  Colors.transparent, // Make textfield background transparent
            ),
          ),
        ),
      ),
    );
  }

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
                  padding: EdgeInsets.symmetric(horizontal:15.w),
                  child: IconButton(
                    icon: SvgPicture.asset(
                      'assets/icons/arrow.svg',
                      width: 28.w,
                      height: 28.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    onPressed: () => Get.back(),
                  ),
                ),

                /// Title
                SizedBox(height: 40.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: HeadingText(
                    fontSize: 24.sp,
                    'Phone Verification',
                    align: TextAlign.left,
                    color: AppColors.textPrimary,
                  ),
                ),

                SizedBox(height: 10.h),

                /// Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: BodyText(
                    fontSize: 16.sp,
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
                    children: List.generate(
                      6,
                      (index) => _buildOtpField(index, context),
                    ),
                  ),
                ),

                SizedBox(height: 60.h),

                /// Verify Button (CustomButton)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: CustomButton(
                    text: "Verify",
                    onPressed: () => Get.toNamed('/createAccount'),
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
}
