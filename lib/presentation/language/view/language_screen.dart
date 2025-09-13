import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  int _selectedIndex = -1; // Track selected language index

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/arrow.svg',
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(
              AppColors.textDark,
              BlendMode.srcIn,
            ), // textDark color
          ),
          onPressed: () => Get.back(),
        ),
        title: HeadingText('Language', color: AppColors.textDark),
        actions: [
          TextButton(
            onPressed: () => Get.toNamed('/onboarding1'),
            child: BodyText(
              'Done',
              color: AppColors.primary,
              style: AppTextStyles.button.copyWith(fontSize: 16.sp),
            ),
          ),
          SizedBox(width: 20.w), // Padding on the right
        ],
        elevation: 0, // Remove shadow for a clean look
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ListView(
                    children: [
                      SizedBox(height: 20.h),
                      _buildLanguageItem(
                        0,
                        'United States (US)',
                        '(English)',
                        'assets/icons/us_flag.svg',
                      ),
                      _buildLanguageItem(
                        1,
                        'Egypt (EG)',
                        '(العربية)',
                        'assets/icons/egypt_flag.svg',
                      ),
                      _buildLanguageItem(
                        2,
                        'Germany (DE)',
                        '(Deutsch)',
                        'assets/icons/germany_flag.svg',
                      ),
                      _buildLanguageItem(
                        3,
                        'Italy (IT)',
                        '(Italiano)',
                        'assets/icons/italy_flag.svg',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguageItem(
    int index,
    String country,
    String language,
    String flagAsset,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index; // Update selected index
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.symmetric(
          vertical: 15.h,
          horizontal: 10.w,
        ), // Increased vertical padding for height
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedIndex == index
                ? AppColors.primary
                : AppColors.textSecondary.withOpacity(0.5),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            SvgPicture.asset(flagAsset, width: 24.w, height: 24.h),
            SizedBox(width: 8.w),
            BodyText(country, color: AppColors.textDark),
            const Spacer(),
            BodyText(
              language,
              color: AppColors.textSecondary,
              style: AppTextStyles.body.copyWith(fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }
}
