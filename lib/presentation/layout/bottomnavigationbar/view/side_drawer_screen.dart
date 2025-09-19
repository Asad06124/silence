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
                padding: EdgeInsets.only(top: 20.h, left: 16.w, right: 16.w), // Move content down internally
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
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeadingDm20(
                            'John Doe',
                            color: Colors.white,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 10.h),
                          SubHeadingDm16(
                            fontSize: 13.sp,
                            'john.doe@example.com',
                            color: Colors.white,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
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
                  colorFilter: ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0),
                    SubHeadingDm16('Help & Support', color: AppColors.textDark),
                  ],
                ),
                onTap: () => Get.toNamed('/helpandsupport'),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 1.h,
                ),
              ),

              /// Archive
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/archive.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0),
                    SubHeadingDm16('Archive', color: AppColors.textDark),
                  ],
                ),
                onTap: () => Get.toNamed('/archivechat'),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 1.h,
                ),
              ),

              /// Rate on Play Store
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/rate.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0),
                    SubHeadingDm16(
                      'Rate on Play Store',
                      color: AppColors.textDark,
                    ),
                  ],
                ),
                onTap: () {},
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 1.h,
                ),
              ),

              const Divider(height: 1, thickness: 1, color: Color(0x1A000000)),

              /// Logout
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/logout.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0),
                    SubHeadingDm16('Logout', color: AppColors.textDark),
                  ],
                ),
                onTap: () => Get.offAllNamed('/login'),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 10.h,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}