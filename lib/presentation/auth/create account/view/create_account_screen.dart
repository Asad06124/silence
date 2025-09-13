// presentation/auth/view/create_account_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/signup/widgets/custom_text_field.dart';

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
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Column(
                    children: [
                      HeadingText(
                        'Create Your Profile',
                        color: AppColors.textPrimary,
                        align: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                // Profile Picture Placeholder
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 140.w,
                      height: 140.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 2.w,
                        ),
                      ),
                      child: Image.asset(
                        'assets/images/avatar.png',
                        width: 116.w,
                        height: 116.h,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      bottom: 5.h,
                      right: 5.w,
                      child: SvgPicture.asset(
                        'assets/add_photo_icon.svg',
                        width: 18.w,
                        height: 18.h,
                        colorFilter: ColorFilter.mode(
                          AppColors.textSecondary, // Grey color (adjust shade if needed)
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                // Add Photo (optional) Text
                BodyText(
                  'Add Photo (optional)',
                  color: AppColors.textPrimary,
                  align: TextAlign.center,
                ),
                SizedBox(height: 40.h),
                // Add Details Text
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 30.w),
                      child: SubHeadingText(
                        'Add Details',
                        color: AppColors.textPrimary,
                        align: TextAlign.left,
                        fontSize: 20.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                // User Name Input
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: CustomTextField(
                    hintText: 'User Name',
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    width: 350.w,
                  ),
                ),
                SizedBox(height: 50.h),
                // Complete Button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      padding: EdgeInsets.symmetric(
                        vertical: 12.h,
                        horizontal: 50.w,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      minimumSize: Size(double.infinity, 48.h),
                    ),
                    child: BodyText(
                      'Complete',
                      color: AppColors.textDark,
                      style: AppTextStyles.button.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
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