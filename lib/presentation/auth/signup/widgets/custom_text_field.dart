// lib/widgets/custom_text_field.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final double? width; // Added optional width parameter

  const CustomTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.keyboardType,
    this.width, // Optional width parameter
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 300.w, // Default width of 300w, adjustable via parameter
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: AppTextStyles.body.copyWith(color: AppColors.textDark), // Dark text
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.secondary, // White background
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}