import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/drawer/side_drawer_screen.dart';

class BottomNavBarScreen extends StatelessWidget {
  const BottomNavBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      drawer: SideDrawerScreen(),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        leading: Builder(
          builder: (context) => GestureDetector(
            onTap: () => Scaffold.of(context).openDrawer(),
            child: Padding(
              padding: EdgeInsets.only(left: 8.w, top: 5.h, bottom: 5.h),
              child: CircleAvatar(
                radius: 8.r,
                backgroundColor: AppColors.secondary,
                child: SvgPicture.asset(
                  'assets/icons/menu.svg',
                  color: AppColors.primary,
                  height: 18.h,
                  width: 18.w,
                ),
              ),
            ),
          ),
        ),
        title: HeadingText('Time2Play', color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              'assets/icons/notification.svg',
              height: 24.h,
              width: 24.w,
              color: AppColors.textPrimary,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(), // Placeholder for content pages
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(top: 5.h),
        height: 85.h,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          boxShadow: [
            BoxShadow(
              color: AppColors.textSecondary.withValues(alpha: 0.2),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: AppColors.secondary,
          selectedLabelStyle: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
          currentIndex: 0, // Static for now
          onTap: (_) {},
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/inbox.svg',
                color: AppColors.primary,
                height: 20.h,
                width: 20.w,
              ),
              label: 'Inbox',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/camera.svg',
                color: AppColors.textSecondary,
                height: 20.h,
                width: 20.w,
              ),
              label: 'Camera',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/profile.svg',
                color: AppColors.textSecondary,
                height: 20.h,
                width: 20.w,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}