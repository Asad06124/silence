// lib/presentation/auth/login/widgets/custom_phone_input.dart
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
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
  final ValueChanged<Country>? onCountrySelected; // Callback for country selection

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
            onTap: () {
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
                    labelText: easy.tr('search_country'), // localized label
                    hintText: easy.tr('start_typing_to_search'), // localized hint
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
                SizedBox(width: 15.w),
                Text(
                  flagAsset, // contains emoji
                  style: TextStyle(fontSize: 22.sp),
                ),
                SizedBox(width: 8.w),
                Text(
                  '+$countryCode',
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(width: 4.w),
                SvgPicture.asset(
                  downArrowAsset,
                  width: 20.w,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.textDark,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 8.w),
              ],
            ),
          ),

          hintText: easy.tr('phone_number_hint'), // localized hint text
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
