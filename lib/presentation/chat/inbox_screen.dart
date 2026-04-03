// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:silence/core/theme/app_text_styles.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_typography.dart';

// class InboxScreen extends StatelessWidget {
//   const InboxScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.secondary,
//       appBar: AppBar(
//         backgroundColor: AppColors.secondary,
//         title: HeadingText('Inbox', color: AppColors.textDark),
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: SvgPicture.asset('assets/icons/search.svg', width: 24.w, height: 24.h, colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn)),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: LayoutBuilder(
//         builder: (context, constraints) {
//           return ListView.builder(
//             padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//             itemCount: 10, // Example item count
//             itemBuilder: (context, index) {
//               return Card(
//                 color: AppColors.primary,
//                 elevation: 2,
//                 margin: EdgeInsets.only(bottom: 10.h),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
//                 child: ListTile(
//                   leading: CircleAvatar(
//                     radius: 25.r,
//                     backgroundImage: const AssetImage('assets/images/user_profile.png'),
//                   ),
//                   title: HeadingText('User $index', color: AppColors.textPrimary, style: AppTextStyles.heading.copyWith(fontSize: 16.sp)),
//                   subtitle: BodyText('Last message...', color: AppColors.textSecondary),
//                   trailing: BodyText('10:30 AM', color: AppColors.textSecondary),
//                   onTap: () => Get.toNamed('/chat'),
//                   contentPadding: EdgeInsets.all(12.w),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }