import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class SideDrawerScreen extends StatelessWidget {
  const SideDrawerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300.w,
      backgroundColor: AppColors.secondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              /// Header
              Container(
                alignment: AlignmentDirectional.topStart,
                height: 214.h,
                width: 335.w,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                margin: EdgeInsets.only(bottom: 10.h),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10.r),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      margin: EdgeInsets.only(right: 10.w),
                      height: 60.h,
                      width: 60.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/user_profile.png', // Placeholder image path
                          fit: BoxFit.cover,
                          width: 60.w,
                          height: 60.h,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Text(
                                'JD', // Fallback if image fails
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeadingText(
                          'John Doe',
                          color: AppColors.textPrimary,
                          style: TextStyle(fontSize: 18.sp),
                        ),
                        BodyText(
                          'john.doe@example.com',
                          color: AppColors.textPrimary,
                          style: TextStyle(fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              /// Help & Support
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/help.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0), // Ensures text starts right after icon
                    BodyText(
                      'Help & Support',
                      color: AppColors.textDark,
                      style: TextStyle(fontSize: 15.sp),
                    ),
                  ],
                ),
                onTap: () {},
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              ),

              /// Archive
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/archive.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0), // Ensures text starts right after icon
                    BodyText(
                      'Archive',
                      color: AppColors.textDark,
                      style: TextStyle(fontSize: 15.sp),
                    ),
                  ],
                ),
                onTap: () {},
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              ),

              /// Rate on Play Store
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/rate.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0), // Ensures text starts right after icon
                    BodyText(
                      'Rate on Play Store',
                      color: AppColors.textDark,
                      style: TextStyle(fontSize: 15.sp),
                    ),
                  ],
                ),
                onTap: () {},
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              ),

              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.textSecondary,
              ),

              /// Logout
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/logout.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0), // Ensures text starts right after icon
                    BodyText(
                      'Logout',
                      color: AppColors.textDark,
                      style: TextStyle(fontSize: 15.sp),
                    ),
                  ],
                ),
                onTap: () {},
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              ),
            ],
          ),
        ),
      ),
    );
  }
}