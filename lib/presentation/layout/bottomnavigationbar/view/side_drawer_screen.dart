import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Import for image caching
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/viewmodel/drawer_controller.dart';

class SideDrawerScreen extends StatelessWidget {
  const SideDrawerScreen({super.key});

  // Lightweight widget used as a placeholder when no image URL is available or loading fails.
  Widget _buildDefaultFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: Colors.white,
      child: Center(
        child: Icon(
          Icons.person,
          size: size * 0.7,
          color: AppColors.primary, // Use primary color for contrast
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get/Put the controller which handles data streaming
    final drawerController = Get.put(DrawerControllerX(), permanent: false);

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
              /// Header (Dynamic User Info)
              Container(
                alignment: AlignmentDirectional.topStart,
                height: 214.h,
                width: 335.w,
                padding: EdgeInsets.only(top: 20.h, left: 16.w, right: 16.w),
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
                    // 🖼️ Dynamic Profile Picture
                    Obx(
                      () => Container(
                        margin: EdgeInsets.only(right: 10.w),
                        height: 60.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white70, width: 2.w),
                        ),
                        child: ClipOval(
                          child: (drawerController
                                  .drawerProfileImageUrl.value.isNotEmpty)
                              ? CachedNetworkImage(
                                  // Uses the cached URL for instant display
                                  imageUrl: drawerController.drawerProfileImageUrl.value,
                                  fit: BoxFit.cover,
                                  width: 60.w,
                                  height: 60.h,
                                  // 🚀 SHOW LOADING INDICATOR HERE
                                  placeholder: (context, url) => Center(
                                    child: SizedBox(
                                      width: 30.w,
                                      height: 30.h,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white, // Visible against primary background
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      _buildDefaultFallback(60.w),
                                )
                              : _buildDefaultFallback(60.w),
                        ),
                      ),
                    ),
                    // 👤 Dynamic Name and Phone Number
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 10.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            Obx(
                              () => HeadingDm20(
                                drawerController.drawerUserName.value,
                                color: Colors.white,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            // Phone Number (fetched from Firestore doc)
                            Obx(
                              () => SubHeadingDm16(
                                fontSize: 13.sp,
                                drawerController.drawerPhoneNumber.value,
                                color: Colors.white,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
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
                  colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                title: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 0),
                    SubHeadingDm16('Help & Support', color: AppColors.textDark),
                  ],
                ),
                onTap: drawerController.goToHelpSupport,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 1.h),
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
                    const SizedBox(width: 0),
                    SubHeadingDm16('Archive', color: AppColors.textDark),
                  ],
                ),
                onTap: drawerController.goToArchive,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 1.h),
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
                    const SizedBox(width: 0),
                    SubHeadingDm16('Rate on Play Store', color: AppColors.textDark),
                  ],
                ),
                onTap: drawerController.rateOnPlayStore,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 1.h),
              ),

              const Divider(height: 1, thickness: 1, color: Color(0x1A000000)),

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
                    const SizedBox(width: 0),
                    SubHeadingDm16('Logout', color: AppColors.textDark),
                  ],
                ),
                onTap: drawerController.logout,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
