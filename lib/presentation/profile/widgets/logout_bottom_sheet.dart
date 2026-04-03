import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:silence/core/theme/app_colors.dart';

class LogoutBottomSheet extends StatelessWidget {
  final VoidCallback onLogout;

  const LogoutBottomSheet({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 86.w,
            height: 3.h,
            margin: EdgeInsets.only(bottom: 20.h, top: 6.h),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Logout Title
          Text(
            easy.tr("logout_account_title"),
            style: TextStyle(
              fontFamily: "DM Sans",
              fontWeight: FontWeight.w700,
              fontSize: 19.sp,
              color: Colors.black,
            ),
          ),

          SizedBox(height: 16.h),

          // Confirmation message
          Container(
            width: 301.w,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0x14000000), width: 0.5),
                bottom: BorderSide(color: Color(0x14000000), width: 0.5),
              ),
            ),
            child: Text(
              easy.tr("logout_account_message"),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "DM Sans",
                fontWeight: FontWeight.w500,
                fontSize: 18.sp,
                height: 1.0,
                color: Colors.black,
              ),
            ),
          ),

          SizedBox(height: 28.h),

          // Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Cancel button
              SizedBox(
                width: 140.w,
                height: 44.h,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0x1A5E5F60),
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    easy.tr("cancel"),
                    style: TextStyle(
                      fontFamily: "DM Sans",
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: const Color(0xFF5E5F60),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 16.w),

              // Logout button
              SizedBox(
                width: 140.w,
                height: 44.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    onLogout();
                  },
                  child: Text(
                    easy.tr("yes_logout"),
                    style: TextStyle(
                      fontFamily: "DM Sans",
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
