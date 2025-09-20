import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/login/widgets/custom_phone_input.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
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
                  child: CustomPhoneInput(
                    controller: _phoneController,
                    countryCode: '+1',
                    flagAsset: 'assets/icons/us_flag.svg',
                    style: const TextStyle(color: Colors.black),
                    onCountryTap: () {
                      // TODO: Open country picker
                    },
                  ),
                ),

                SizedBox(height: 40.h),

                /// Send Code Button (CustomButton)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: CustomButton(
                    text: "Send Code",
                    onPressed: () => Get.toNamed('/otp'),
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
