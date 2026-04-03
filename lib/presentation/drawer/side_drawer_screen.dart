// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_typography.dart';

// class SideDrawerScreen extends StatelessWidget {
//   const SideDrawerScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: AppColors.secondary,
//       child: SafeArea(
//         child: Column(
//           children: [
//             Container(
//               padding: EdgeInsets.all(20.w),
//               color: AppColors.primary,
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 30.r,
//                     backgroundImage: const AssetImage('assets/images/user_profile.png'),
//                   ),
//                   SizedBox(width: 15.w),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       HeadingText('John Doe', color: AppColors.textPrimary),
//                       BodyText('john.doe@example.com', color: AppColors.textSecondary),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: ListView(
//                 padding: EdgeInsets.zero,
//                 children: [
//                   _buildDrawerItem('Home', 'assets/icons/home.svg', () => Get.offNamed('/home')),
//                   _buildDrawerItem('Profile', 'assets/icons/profile.svg', () => Get.toNamed('/profile')),
//                   _buildDrawerItem('Settings', 'assets/icons/settings.svg', () => Get.toNamed('/settings')),
//                   _buildDrawerItem('Logout', 'assets/icons/logout.svg', () => Get.offAllNamed('/login')),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawerItem(String title, String iconPath, VoidCallback onTap) {
//     return ListTile(
//       leading: SvgPicture.asset(iconPath, width: 24.w, height: 24.h, colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn)),
//       title: BodyText(title, color: AppColors.textDark),
//       onTap: onTap,
//       contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//     );
//   }
// }