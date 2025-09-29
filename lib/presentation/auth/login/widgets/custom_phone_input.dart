// lib/presentation/auth/login/widgets/custom_phone_input.dart
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';

class CustomPhoneInput extends StatelessWidget {
  final TextEditingController? controller;
  final String countryCode;
  final String flagAsset;
  final String downArrowAsset;
  final VoidCallback? onCountryTap;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final ValueChanged<Country>? onCountrySelected; // Add callback for country selection

  const CustomPhoneInput({
    super.key,
    this.controller,
    this.countryCode = '+1',
    this.flagAsset = 'assets/icons/us_flag.svg',
    this.downArrowAsset = 'assets/icons/arrow_drop_down.svg',
    this.onCountryTap,
    this.style,
    this.onChanged,
    this.onCountrySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        cursorColor: AppColors.secondary,
        style: style,
        onChanged: onChanged,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 12.w),
          prefixIcon: GestureDetector(
            onTap: onCountryTap ??
                () {
                  showCountryPicker(
                    context: context,
                    showPhoneCode: true,
                    onSelect: (Country country) {
                      if (onCountrySelected != null) {
                        onCountrySelected!(country);
                      }
                    },
                    countryListTheme: CountryListThemeData(
                      borderRadius: BorderRadius.circular(10.r),
                      inputDecoration: InputDecoration(
                        labelText: 'Search',
                        hintText: 'Start typing to search',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                  );
                },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 20.w),
                SvgPicture.asset(
                  flagAsset,
                  width: 24.w,
                  height: 24.h,
                ),
                SizedBox(width: 8.w),
                Text(
                  countryCode,
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                    height: 1.0,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(width: 4.w),
                SvgPicture.asset(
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
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: AppColors.secondary, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide(color: AppColors.secondary, width: 1),
          ),
        ),
      ),
    );
  }
}