import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class LanguageSelectionDialog extends StatelessWidget {
  const LanguageSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(width: 1.w, color: AppColors.textSecondary.withOpacity(0.5)),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 256.w,
        height: 525.h,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(width: 1.w, color: AppColors.textSecondary.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title and Subtitle
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  HeadingText(
                    'Sign Language',
                    color: AppColors.textPrimary,
                    fontSize: 24.sp,
                    isBold: true,
                  ),
                  SizedBox(height: 8.h),
                  BodyText(
                    'Choose your preferred language',
                    color: AppColors.textSecondary,
                    fontSize: 16.sp,
                  ),
                ],
              ),
            ),
            // Text Languages Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BodyText(
                    'Text Languages',
                    color: AppColors.textPrimary,
                    fontSize: 16.sp,
                    isBold: true,
                  ),
                  SizedBox(height: 16.h),
                  RadioListTile<String>(
                    value: 'arabic',
                    groupValue: null,
                    onChanged: (value) {},
                    title: Text(
                      'Arabic',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16.sp,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    activeColor: AppColors.primary,
                  ),
                  RadioListTile<String>(
                    value: 'hebrew',
                    groupValue: null,
                    onChanged: (value) {},
                    title: Text(
                      'Hebrew',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16.sp,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            // Language Settings Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/star.svg', // Replace with star icon path
                    width: 20.w,
                    height: 20.h,
                    colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                  ),
                  SizedBox(width: 8.w),
                  BodyText(
                    'Language Settings',
                    color: AppColors.primary,
                    fontSize: 16.sp,
                    isBold: true,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            // Sign Languages Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BodyText(
                    'Sign Languages',
                    color: AppColors.textPrimary,
                    fontSize: 16.sp,
                    isBold: true,
                  ),
                  SizedBox(height: 16.h),
                  RadioListTile<String>(
                    value: 'asl',
                    groupValue: null,
                    onChanged: (value) {},
                    title: Row(
                      children: [
                        BodyText(
                          'American Sign Language',
                          color: AppColors.textPrimary,
                          fontSize: 16.sp,
                        ),
                        SizedBox(width: 8.w),
                        BodyText(
                          'ASL - English',
                          color: AppColors.textSecondary,
                          fontSize: 14.sp,
                        ),
                      ],
                    ),
                    activeColor: AppColors.primary,
                  ),
                  RadioListTile<String>(
                    value: 'arabic_sign',
                    groupValue: null,
                    onChanged: (value) {},
                    title: BodyText(
                      'Arabic Sign Language',
                      color: AppColors.textPrimary,
                      fontSize: 16.sp,
                    ),
                    activeColor: AppColors.primary,
                  ),
                  RadioListTile<String>(
                    value: 'israeli_sign',
                    groupValue: null,
                    onChanged: (value) {},
                    title: BodyText(
                      'Israeli Sign Language',
                      color: AppColors.textPrimary,
                      fontSize: 16.sp,
                    ),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            // Save Button
            Padding(
              padding: EdgeInsets.all(20.w),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  minimumSize: Size(double.infinity, 50.h),
                ),
                child: BodyText(
                  'Save',
                  color: Colors.white,
                  fontSize: 16.sp,
                  isBold: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}