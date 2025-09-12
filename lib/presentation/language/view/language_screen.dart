import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              SizedBox(height: 50.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: SvgPicture.asset('assets/back_icon.svg', width: 24.w, height: 24.h),
                      onPressed: () => Get.back(),
                    ),
                    HeadingText('Language', color: AppColors.textPrimary),
                    SizedBox(width: 24.w), // Placeholder for symmetry
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ListView(
                    children: [
                      SizedBox(height: 20.h),
                      _buildLanguageItem('United States (US)', 'English', 'assets/us_flag.svg'),
                      _buildLanguageItem('Egypt (EG)', 'العربية', 'assets/egypt_flag.svg'),
                      _buildLanguageItem('Germany (DE)', 'Deutsch', 'assets/germany_flag.svg'),
                      _buildLanguageItem('Italy (IT)', 'Italiano', 'assets/italy_flag.svg'),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    padding: EdgeInsets.symmetric(vertical: 15.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  ),
                  child: BodyText('Done', color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguageItem(String country, String language, String flagAsset) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          SvgPicture.asset(flagAsset, width: 24.w, height: 24.h),
          SizedBox(width: 10.w),
          Expanded(child: BodyText('$country ($language)', color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}