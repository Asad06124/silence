import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final List<FocusNode> otpFocusNodes = List.generate(
      6,
      (index) => FocusNode(),
    );

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50.h),

                    /// Back Icon
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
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

                    SizedBox(height: 40.h),

                    /// Title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: HeadingText(
                        fontSize: 24.sp,
                        easy.tr('otp_title'),
                        align: TextAlign.left,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    /// Subtitle (Fixed for Arabic '+' sign issue)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16.sp,
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            TextSpan(text: easy.tr('otp_subtitle')),
                            const TextSpan(text: ' '),
                            WidgetSpan(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  authController.phoneNumber.value,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16.sp,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// OTP Input Fields (6 digits)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        textDirection: TextDirection.ltr,
                        children: List.generate(
                          6,
                          (index) => _buildOtpField(
                            index,
                            context,
                            authController,
                            otpFocusNodes,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 60.h),

                    /// Verify Button (CustomButton)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Obx(
                        () => CustomButton(
                          text: authController.isLoading.value
                              ? easy.tr('verifying')
                              : easy.tr('verify'),
                          onPressed: () {
                            if (!authController.isLoading.value) {
                              authController.verifyOtp();
                            }
                          },
                          textColor: AppColors.textDark,
                        ),
                      ),
                    ),

                    SizedBox(height: 50.h),

                    /// Didn't receive? Resend (Fixed RTL issue for timer)
                    Center(
                      child: Obx(() {
                        final seconds = authController.resendSeconds.value;
                        return RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: easy.tr('didnt_receive_code'),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14.sp,
                                  color: AppColors.secondary,
                                ),
                              ),
                              if (seconds > 0)
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      ' ${easy.tr('resend_code_in')} ${seconds}s',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14.sp,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: GestureDetector(
                                    onTap: () => authController.resendOtp(),
                                    child: Text(
                                      ' ${easy.tr('resend')}',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFF4AE13),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ),

                    SizedBox(height: 40.h),
                  ],
                ),
              );
            },
          ),

          /// Loading Overlay
          Obx(
            () => authController.isLoading.value
                ? Container(
                    color: AppColors.primary.withOpacity(0.7),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.secondary,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpField(
    int index,
    BuildContext context,
    AuthController authController,
    List<FocusNode> focusNodes,
  ) {
    return Directionality(
      textDirection: TextDirection.ltr, // Keep OTP digits LTR always
      child: SizedBox(
        width: 45.w,
        height: 55.h,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Display the OTP digit reactively
                Obx(
                  () => Text(
                    authController.otpDigits[index].isNotEmpty
                        ? authController.otpDigits[index]
                        : '',
                    style: AppTextStyles.heading.copyWith(
                      fontSize: 20.sp,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                // TextField for input
                TextField(
                  focusNode: focusNodes[index],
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
                    authController.setOtpDigit(index, value);
                    if (value.length == 1) {
                      if (index < 5) {
                        focusNodes[index + 1].requestFocus();
                      } else {
                        focusNodes[index].unfocus();
                      }
                    } else if (value.isEmpty && index > 0) {
                      focusNodes[index - 1].requestFocus();
                    }
                  },
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    counterText: "",
                    border: InputBorder.none,
                    fillColor: Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
