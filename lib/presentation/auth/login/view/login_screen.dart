// lib/presentation/auth/login/view/login_screen.dart
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/auth/login/widgets/custom_phone_input.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

// Reset data each time LoginScreen rebuilds
authController.resetState();

    final TextEditingController phoneController = TextEditingController();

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
                    SizedBox(height: 100.h),

                    /// Logo/Image
                    Center(
                      child: Image.asset(
                        'assets/images/logo_silence.png',
                        width: 144.w,
                        height: 144.h,
                        fit: BoxFit.contain,
                      ),
                    ),

                    SizedBox(height: 30.h),

                    /// Title
                    Center(
                      child: HeadingText(
                        'Let’s Get Started!',
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    /// Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 33.w),
                      child: BodyText(
                        'Please enter your phone number to verify your identity. You will receive a code on this number',
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// Phone Label
                    Padding(
                      padding: EdgeInsets.only(left: 40.w, bottom: 8.h),
                      child: BodyText(
                        'Phone',
                        align: TextAlign.left,
                        color: AppColors.secondary,
                      ),
                    ),

                    /// Phone Input
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Obx(
                        () => CustomPhoneInput(
                          controller: phoneController,
                          countryCode: authController.selectedCountryCode.value,
                          flagAsset: authController.selectedCountryFlag.value,
                          downArrowAsset: 'assets/icons/arrow_drop_down.svg',
                          style: const TextStyle(color: Colors.black),
                          onCountrySelected: (Country country) {
                            authController.setCountry(
                              country.phoneCode,
                              country.flagEmoji,
                            );
                          },
                          onChanged: (value) {
                            authController.setPhoneNumber(
                              '+' + authController.selectedCountryCode.value + value,
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// Send Code Button (CustomButton)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Obx(
                        () => CustomButton(
                          text: authController.isLoading.value ? 'Sending...' : 'Send Code',
                          onPressed: () {
                            if (!authController.isLoading.value) {
                              authController.sendOtp();
                            }
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: 50.h),
                  ],
                ),
              );
            },
          ),
          // Loading Overlay
          Obx(() => authController.isLoading.value
              ? Container(
                  color: AppColors.primary.withOpacity(0.7),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}