import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';

class DeleteAccountBottomSheet extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteAccountBottomSheet({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 438.w,
      height: 278.h,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Wrap(
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 1.h),
              height: 2.h,
              width: 70.w,
              decoration: BoxDecoration(
                color: const Color(0xffB7B7B7),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Text(
              "Delete Account?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w600,
                fontSize: 22.sp,
                color: const Color(0xFFF44336),
                height: 1.0,
                letterSpacing: 0.0,
              ),
            ),
          ),
          SizedBox(height: 48.h),
          Text(
            "Are you sure you want to delete your Account?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontWeight: FontWeight.w500,
              fontSize: 18.sp,
              height: 1.0,
              letterSpacing: 0.0,
              color: const Color(0xFF374151),
            ),
          ),
          SizedBox(height: 48.h), // Empty space between text and buttons
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  onTap: () => Get.back(),
                  hieght: 46.h,
                  borderRadius: BorderRadius.all(Radius.circular(12.r)),
                  text: "Cancel",
                  btColor: const Color(0xff5E5F60).withOpacity(0.1),
                  textColor: const Color(0xff5E5F60),
                  textStyle: TextStyle(
                    fontFamily: 'DM Sans',
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    height: 1.0,
                    letterSpacing: 0.0,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: CustomButton(
                  onTap: onDelete,
                  hieght: 46.h,
                  borderRadius: BorderRadius.all(Radius.circular(12.r)),
                  text: "Yes, Delete",
                  btColor: const Color(0xFFF44336),
                  textColor: Colors.white,
                  textStyle: TextStyle(
                    fontFamily: 'DM Sans',
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    height: 1.0,
                    letterSpacing: 0.0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final VoidCallback onTap;
  final double hieght;
  final BorderRadius borderRadius;
  final String text;
  final Color btColor;
  final Color textColor;
  final TextStyle? textStyle;

  const CustomButton({
    super.key,
    required this.onTap,
    required this.hieght,
    required this.borderRadius,
    required this.text,
    this.btColor = const Color(0xFF7A52C5),
    this.textColor = Colors.white,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: hieght,
        decoration: BoxDecoration(color: btColor, borderRadius: borderRadius),
        child: Center(
          child: Text(
            text,
            style: textStyle ??
                TextStyle(
                  color: textColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}