import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/signup/widgets/custom_text_field.dart';
import 'package:silence/presentation/widgets/custom_button.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 40.h),

                /// Top Heading Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: 20.h,
                        right: 20.w,
                        left: 20.w,
                      ),
                      child: HeadingText(
                        'Last Simple Step',
                        color: AppColors.textPrimary,
                        align: TextAlign.start,
                        fontSize: 25.sp, // ✅ responsive
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 30.h),

                /// Center Heading
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Column(
                    children: [
                      HeadingText(
                        'Create Your Profile',
                        color: AppColors.textPrimary,
                        align: TextAlign.center,
                        fontSize: 23.sp, // ✅ responsive
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                /// Profile Picture Placeholder
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 130.w,
                      height: 130.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors
                            .primary, // Changed to primary color background
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 5.w,
                        ),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/person.svg', // Replace with your person SVG path
                          width: 123.w, // Adjust size to fit within the circle
                          height: 123.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 4.h,
                      right: 12.w,
                      child: Container(
                        width: 24.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.add, // Simple + icon
                            size: 22
                                .sp, // Adjusted size to match the original SVG dimensions
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFBFB9B9), // #BFB9B9 color
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                /// Add Photo (optional) Text
                BodyText(
                  'Add Photo (optional)',
                  color: AppColors.textPrimary,
                  align: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                /// Add Details Heading
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 30.w),
                      child: SubHeadingText(
                        'Add Details',
                        color: AppColors.textPrimary,
                        align: TextAlign.left,
                        fontSize: 20.sp, // ✅ responsive
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                /// User Name Input
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: CustomTextField(
                    hintText: 'Enter User Name',
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    width: double.infinity, // ✅ fills available width
                  ),
                ),

                SizedBox(height: 60.h),

                /// Complete Button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: CustomButton(
                    text: 'Complete',
                    onPressed: () {
                      // your action here
                      Get.toNamed('/navigationbar');
                    },
                    backgroundColor: AppColors.textPrimary,
                    textColor: AppColors.textDark,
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
