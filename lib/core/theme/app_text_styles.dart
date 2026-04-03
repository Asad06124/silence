import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Headings (like "Break Communication Barriers")
  static TextStyle heading = GoogleFonts.dmSans(
    fontWeight: FontWeight.w600,
    fontSize: 20.sp,
    color: AppColors.textPrimary,
  );

  // Body / Description (like the small paragraph)
  static TextStyle body = GoogleFonts.dmSans(
    fontWeight: FontWeight.w400,
    fontSize: 14.sp,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Button Text (for action buttons)
  static TextStyle button = GoogleFonts.dmSans(
    fontWeight: FontWeight.w600,
    fontSize: 16.sp,
    color: AppColors.secondary,
  );
}
