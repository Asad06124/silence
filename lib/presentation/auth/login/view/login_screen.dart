// lib/presentation/auth/login/view/login_screen.dart
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/auth/login/widgets/custom_phone_input.dart';
import 'package:silence/presentation/widgets/custom_button.dart';
import 'package:easy_localization/easy_localization.dart' as easy;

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
                        easy.tr('login_title'), // "Let’s Get Started!"
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    /// Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 33.w),
                      child: BodyText(
                        easy.tr(
                          'login_subtitle',
                        ), // "Please enter your phone number..."
                        align: TextAlign.center,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// Phone Label
                    Padding(
                      padding: EdgeInsets.only(left: 40.w, bottom: 8.h),
                      child: BodyText(
                        easy.tr('phone_label'), // "Phone"
                        align: TextAlign.left,
                        color: AppColors.secondary,
                      ),
                    ),

                    /// Phone Input
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Obx(
                        () => Directionality(
                          textDirection: TextDirection
                              .ltr, // 👈 Always keep phone input left-to-right
                          child: CustomPhoneInput(
                            controller: phoneController,
                            countryCode:
                                authController.selectedCountryCode.value,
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
                                '+' +
                                    authController.selectedCountryCode.value +
                                    value,
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// Send Code Button
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Obx(
                        () => CustomButton(
                          text: authController.isLoading.value
                              ? easy.tr('sending') // "Sending..."
                              : easy.tr('send_code'), // "Send Code"
                          onPressed: () async {
                            if (!authController.isLoading.value) {
                              authController.isLoading.value = true;

                              // ⏳ Add a short delay before sending OTP
                              await Future.delayed(
                                const Duration(milliseconds: 800),
                              );

                              await authController.sendOtp();

                              // ✅ Keep loading overlay until sendOtp completes
                              authController.isLoading.value = false;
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
}
