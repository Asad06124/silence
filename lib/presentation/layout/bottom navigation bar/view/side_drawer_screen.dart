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
      backgroundColor: AppColors.secondary,
      child: SafeArea(
        child: Column(
          children: [
            // Profile Section (Reused Layout)
            Container(
              padding: EdgeInsets.all(20.w),
              color: AppColors.primary,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30.r,
                    backgroundImage: const AssetImage('assets/images/user_profile.png'),
                  ),
                  SizedBox(width: 15.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeadingText('John Doe', color: AppColors.textPrimary),
                      BodyText('john.doe@example.com', color: AppColors.textSecondary),
                    ],
                  ),
                ],
              ),
            ),
            // Simplified Menu Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem('Help & Support', 'assets/icons/help.svg', () {}),
                  _buildDrawerItem('Archive', 'assets/icons/archive.svg', () {}),
                  _buildDrawerItem('Rate on Play Store', 'assets/icons/rate.svg', () {}),
                  _buildDrawerItem('Logout', 'assets/icons/logout.svg', () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(String title, String iconPath, VoidCallback onTap) {
    return ListTile(
      leading: SvgPicture.asset(iconPath, width: 24.w, height: 24.h, colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn)),
      title: BodyText(title, color: AppColors.textDark),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
    );
  }
}