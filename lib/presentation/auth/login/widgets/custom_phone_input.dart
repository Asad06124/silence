import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';

class CustomPhoneInput extends StatelessWidget {
  final TextEditingController? controller;
  final String countryCode;
  final String flagAsset;
  final String downArrowAsset; // 👈 Pass your down arrow SVG
  final VoidCallback? onCountryTap;

  const CustomPhoneInput({
    super.key,
    this.controller,
    this.countryCode = '+1',
    this.flagAsset = 'assets/icons/us_flag.svg',
    this.downArrowAsset = 'assets/icons/arrow_drop_down.svg', // default path
    this.onCountryTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.h,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        cursorColor: AppColors.secondary,
        style: AppTextStyles.body.copyWith(
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
          prefixIcon: GestureDetector(
            onTap: onCountryTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 20.w),
                SvgPicture.asset(
                  flagAsset,
                  width: 20.w,
                  height: 20.h,
                ),
                SizedBox(width: 8.w),
                Text(
                  countryCode,
                  style: TextStyle(
                    fontFamily: 'Quicksand',   // Quicksand font
                    fontWeight: FontWeight.w500, // Medium (500)
                    fontSize: 15.sp,             // 15px adaptive
                    height: 1.0,                 // line-height 100%
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(width: 4.w),
                SvgPicture.asset( // 👈 Using SVG for down icon
                  downArrowAsset,
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.textDark,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 10.w),
              ],
            ),
          ),
          hintText: 'Phone Number',
          hintStyle: AppTextStyles.body.copyWith(
            color: AppColors.textSecondary,
          ),
          filled: true,
          fillColor: AppColors.secondary,
      border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(10.r), // 👈 reduced from 20.r
  borderSide: BorderSide.none,
),
focusedBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(10.r), // 👈 reduced
  borderSide: BorderSide(color: AppColors.secondary, width: 1.5),
),
enabledBorder: OutlineInputBorder(
  borderRadius: BorderRadius.circular(10.r), // 👈 reduced
  borderSide: BorderSide(color: AppColors.secondary, width: 1),
),

       

        ),
      ),
    );
  }
}
