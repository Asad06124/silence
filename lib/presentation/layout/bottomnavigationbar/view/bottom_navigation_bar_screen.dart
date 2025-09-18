import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/camera/view/camera_screen.dart';
import 'package:silence/presentation/chat/inbox_screen.dart';
import 'package:silence/presentation/drawer/side_drawer_screen.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/view/side_drawer_screen.dart';
import 'package:silence/presentation/layout/layoutchat/inbox_screen.dart';

// Controller for Bottom Navigation
class BottomNavController extends GetxController {
  var selectedIndex = 0.obs;

  void changeTab(int index) {
    selectedIndex.value = index;
  }
}

class BottomNavBarScreen extends StatelessWidget {
  BottomNavBarScreen({super.key});

  final BottomNavController controller = Get.put(BottomNavController());
  final List<Widget> pages = [
    const InboxScreen(), // Inbox as default
    const CameraScreen(), // Replace with CameraScreen
    Container(), // Placeholder for ProfileScreen
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Obx(() => pages[controller.selectedIndex.value]),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(top: 5.h),
        height: 85.h,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          boxShadow: [
            BoxShadow(
              color: AppColors.textSecondary.withOpacity(0.2),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: AppColors.secondary,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
            color: AppColors.primary,
          ),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12.sp,
            color: AppColors.textSecondary,
          ),
          currentIndex: controller.selectedIndex.value,
          onTap: (index) {
            controller.changeTab(index);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/inbox.svg',
                color: controller.selectedIndex.value == 0
                    ? AppColors.primary
                    : AppColors.textSecondary,
                height: 24.h,
                width: 24.w,
              ),
              label: 'Inbox',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/camera.svg',
                color: controller.selectedIndex.value == 1
                    ? AppColors.primary
                    : AppColors.textSecondary,
                height: 24.h,
                width: 24.w,
              ),
              label: 'Camera',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/profile.svg',
                color: controller.selectedIndex.value == 2
                    ? AppColors.primary
                    : AppColors.textSecondary,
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
