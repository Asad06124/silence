import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/constants/sign_language_type.dart'; // Import the enum

class LanguageSelectionDialog extends StatelessWidget {
  final Function(SignLanguageType)? onLanguageSelected;

  const LanguageSelectionDialog({super.key, this.onLanguageSelected});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: SingleChildScrollView(
        child: Container(
          width: 180.w,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/language.svg",
                          width: 16.w,
                          height: 16.h,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Sign Language",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 18.sp,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Icon(Icons.close, size: 20.sp, color: Colors.black),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),
                Text(
                  "Choose your preferred language",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    fontSize: 15.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                Divider(height: 32.h, color: const Color(0xFFE5E7EB)),

                //SizedBox(height: 16.h),

                // /// Section - Text Languages (Optional, can be ignored for now)
                // Row(
                //   children: [
                //     Icon(
                //       Icons.language,
                //       color: const Color(0xFF6B7280),
                //       size: 18.sp,
                //     ),
                //     SizedBox(width: 8.w),
                //     Text(
                //       "Text Languages",
                //       style: TextStyle(
                //         fontFamily: "Poppins",
                //         fontWeight: FontWeight.w500,
                //         fontSize: 14.sp,
                //         color: const Color(0xFF6B7280),
                //       ),
                //     ),
                //   ],
                // ),
                // SizedBox(height: 10.h),
                // _buildLanguageTile("Arabic", "العربية", icon: null),
                // _buildLanguageTile("Hebrew", "עברית", icon: null),

                // Divider(height: 32.h, color: const Color(0xFFE5E7EB)),

                // /// Section - Sign Languages
                // Row(
                //   children: [
                //     SvgPicture.asset(
                //       "assets/icons/hand_icon.svg",
                //       width: 18.w,
                //       height: 18.h,
                //       color: AppColors.primary,
                //     ),
                //     SizedBox(width: 6.w),
                //     Text(
                //       "Sign Languages",
                //       style: TextStyle(
                //         fontFamily: "Poppins",
                //         fontWeight: FontWeight.w500,
                //         fontSize: 13.sp,
                //         color: AppColors.primary,
                //       ),
                //     ),
                //   ],
                // ),
                //SizedBox(height: 12.h),

                _buildLanguageTile(
                  "American Sign Language",
                  "ASL - English",
                  icon: "assets/icons/hand_icon.svg",
                  onTap: () => onLanguageSelected?.call(SignLanguageType.english),
                ),
                _buildLanguageTile(
                  "لغة الإشارة العربية",
                  "Arabic Sign Language",
                  icon: "assets/icons/hand_icon.svg",
                  onTap: () => onLanguageSelected?.call(SignLanguageType.arabic),
                ),
                _buildLanguageTile(
                  "שפת הסימנים העברית",
                  "Israeli Sign Language",
                  icon: "assets/icons/hand_icon.svg",
                  onTap: () => onLanguageSelected?.call(SignLanguageType.israel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(String title, String subtitle, {String? icon, VoidCallback? onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: GestureDetector(
        onTap: onTap ?? () => Navigator.of(Get.context!).pop(), // Default to close if no onTap
        child: Row(
          children: [
            if (icon == null)
              Container(
                width: 32.w,
                height: 32.h,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.language,
                    color: const Color(0xFF6B7280),
                    size: 20.sp,
                  ),
                ),
              )
            else
              Container(
                width: 32.w,
                height: 32.h,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    icon,
                    width: 16.w,
                    height: 16.h,
                    color: AppColors.primary,
                  ),
                ),
              ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500,
                      fontSize: 15.sp,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}