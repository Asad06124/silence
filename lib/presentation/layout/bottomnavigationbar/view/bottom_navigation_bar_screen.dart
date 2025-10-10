import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/camera_screen.dart';
import 'package:silence/presentation/chat/inbox_screen.dart'; // Renamed to a generic path
import 'package:silence/presentation/layout/layoutchat/inbox/view/inbox_screen.dart';
import 'package:silence/presentation/profile/view/profile_screen.dart';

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
    const InboxScreen(),
    const CameraScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // This is crucial for handling the keyboard. Setting it to `true` allows
      // the scaffold to resize when the keyboard appears, which prevents overflow.
      resizeToAvoidBottomInset: true,
      body: Obx(() => pages[controller.selectedIndex.value]),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(top: 5.h),
        // Use a more responsive height to prevent overflow in landscape.
        // The default BottomNavigationBar has a height of 56.
        // We can make it a bit larger for visual appeal.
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
        child: Obx(
          () => BottomNavigationBar(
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
            onTap: (index) => controller.changeTab(index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            showUnselectedLabels: true,
            items: [
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/inbox.svg',
                  colorFilter: ColorFilter.mode(
                    controller.selectedIndex.value == 0
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                  height: 24.h,
                  width: 24.w,
                ),
                label: 'Inbox',
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/camera.svg',
                  colorFilter: ColorFilter.mode(
                    controller.selectedIndex.value == 1
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                  height: 24.h,
                  width: 24.w,
                ),
                label: 'Camera',
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/profile.svg',
                  colorFilter: ColorFilter.mode(
                    controller.selectedIndex.value == 2
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                  height: 20.h,
                  width: 20.w,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
