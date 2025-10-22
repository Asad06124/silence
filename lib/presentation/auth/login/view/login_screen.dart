import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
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
    final Logger logger = Logger(); // Initialize logger

    // Reset state
    authController.resetState();
    logger.i('LoginScreen: State reset');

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
                        easy.tr('login_subtitle'), // "Please enter your phone number..."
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
                          textDirection: TextDirection.ltr,
                          child: CustomPhoneInput(
                            controller: phoneController,
                            countryCode: authController.selectedCountryCode.value,
                            flagAsset: authController.selectedCountryFlag.value,
                            downArrowAsset: 'assets/icons/arrow_drop_down.svg',
                            style: const TextStyle(color: Colors.black),
                            onCountrySelected: (Country country) {
                              authController.setCountry(country.phoneCode, country.flagEmoji);
                              logger.i('LoginScreen: Country selected - ${country.phoneCode} ${country.flagEmoji}');
                            },
                            onChanged: (value) {
                              final fullNumber = '+' + authController.selectedCountryCode.value + value;
                              authController.setPhoneNumber(fullNumber);
                              logger.i('LoginScreen: Phone number set - $fullNumber');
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
                              logger.i('LoginScreen: Send Code button pressed');

                              // Show feedback
                              Get.snackbar(
                                'Sending OTP',
                                'Please wait while we verify your number.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.primary,
                                colorText: Colors.white,
                                margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                                borderRadius: 12.r,
                                boxShadows: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                                duration: const Duration(seconds: 3),
                                isDismissible: true,
                              );

                              try {
                                await authController.sendOtp();
                                logger.i('LoginScreen: sendOtp completed, verificationId: ${authController.authService.verificationId}');

                                if (authController.authService.verificationId != null) {
                                  logger.i('LoginScreen: Navigating to OTP screen');
                                  await Future.delayed(const Duration(milliseconds: 300));
                                  Get.toNamed(
                                    '/otp',
                                    arguments: {
                                      'verificationId': authController.authService.verificationId,
                                    },
                                  );
                                } else {
                                  logger.e('LoginScreen: VerificationId is null, navigation aborted');
                                  Get.snackbar(
                                    'Error',
                                    'Failed to send OTP. Please try again.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              } catch (e, s) {
                                logger.e('LoginScreen: sendOtp failed', error: e, stackTrace: s);
                                Get.snackbar(
                                  'Error',
                                  'An error occurred: $e',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              } finally {
                                authController.isLoading.value = false;
                              }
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