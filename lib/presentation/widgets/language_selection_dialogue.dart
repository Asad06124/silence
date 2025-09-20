import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';

class LanguageSelectionDialog extends StatelessWidget {
  const LanguageSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: SingleChildScrollView( // Added for responsiveness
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
              maxHeight: MediaQuery.of(context).size.height * 0.9, // Limit height to 90% of screen
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Use minimum space
              children: [
                /// Header
                /// Header with Close Icon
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

                    /// Close (X) Icon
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
                Divider(height: 32.h, color: const Color(0xFFE5E7EB)), // Added divider

                SizedBox(height: 16.h),

                /// Section - Text Languages
                Row(
                  children: [
                    Icon(
                      Icons.language,
                      color: const Color(0xFF6B7280),
                      size: 18.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Text Languages",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),

                _buildLanguageTile("Arabic", "العربية"),
                _buildLanguageTile("Hebrew", "עברית"),

                Divider(height: 32.h, color: const Color(0xFFE5E7EB)),

                /// Section - Language Settings
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 23.0),
                      child: Icon(
                        Icons.settings,
                        color: AppColors.primary,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w), // <-- Added more padding
                    Text(
                      "Language Settings",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 15.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 25.h),

                /// Section - Sign Languages
                Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/hand_icon.svg",
                      width: 18.w,
                      height: 18.h,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      "Sign Languages",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 13.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                _buildLanguageTile(
                  "American Sign Language",
                  "ASL - English",
                  icon: "assets/icons/hand_icon.svg",
                ),
                _buildLanguageTile(
                  "لغة الإشارة العربية",
                  "Arabic Sign Language",
                  icon: "assets/icons/hand_icon.svg",
                ),
                _buildLanguageTile(
                  "שפת הסימנים העברית",
                  "Israeli Sign Language",
                  icon: "assets/icons/hand_icon.svg",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(String title, String subtitle, {String? icon}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          if (icon == null) // Text languages (Arabic, Hebrew) use default icon
            Container(
              width: 32.w,
              height: 32.h,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6), // Circular #F3F4F6 bg for text languages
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
          else // Sign languages use the provided SVG icon
            Container(
              width: 32.w,
              height: 32.h,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6), // Circular #F3F4F6 bg for all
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
    );
  }
}