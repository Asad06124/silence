import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/camera_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/view/inbox_screen.dart';
import 'package:silence/presentation/profile/view/profile_screen.dart';

class BottomNavBarScreen extends StatefulWidget {
  const BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

/// Controller for Bottom Navigation
class BottomNavController extends GetxController {
  var selectedIndex = 0.obs;

  void changeTab(int index) {
    selectedIndex.value = index;
  }
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen> {
  final BottomNavController controller = Get.put(BottomNavController());
  final List<Widget> pages = [
    const InboxScreen(),
    const CameraScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Obx(() => pages[controller.selectedIndex.value]),
      bottomNavigationBar: Container(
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
        child: SafeArea(
          top: false, // don't add top padding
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
              onTap: (index) async {
                if (index == 1) {
                  final cameraController = Get.find<AppCameraController>();
                  await cameraController.requestCameraPermissions();
                }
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
                    colorFilter: ColorFilter.mode(
                      controller.selectedIndex.value == 0
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      BlendMode.srcIn,
                    ),
                    height: 24.h,
                    width: 24.w,
                  ),
                  label: easy.tr('inbox'),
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
                  label: easy.tr('camera'),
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
                  label: easy.tr('profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
