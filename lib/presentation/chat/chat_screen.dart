// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:silence/core/theme/app_text_styles.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_typography.dart';

// class ChatScreen extends StatelessWidget {
//   const ChatScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.secondary,
//       appBar: AppBar(
//         backgroundColor: AppColors.secondary,
//         leading: IconButton(
//           icon: SvgPicture.asset('assets/back_icon.svg', width: 24.w, height: 24.h, colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn)),
//           onPressed: () => Get.back(),
//         ),
//         title: Row(
//           children: [
//             CircleAvatar(
//               radius: 20.r,
//               backgroundImage: const AssetImage('assets/images/user_profile.png'),
//             ),
//             SizedBox(width: 10.w),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 HeadingText('John Doe', color: AppColors.textDark, style: AppTextStyles.heading.copyWith(fontSize: 16.sp)),
//                 BodyText('Online', color: AppColors.textSecondary),
//               ],
//             ),
//           ],
//         ),
//         elevation: 0,
//       ),
//       body: LayoutBuilder(
//         builder: (context, constraints) {
//           return Column(
//             children: [
//               Expanded(
//                 child: ListView(
//                   padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//                   children: [
//                     _buildMessage(true, 'Hello! How can I assist you today?', '10:00 AM'),
//                     _buildMessage(false, 'Hi! I need help with sign language.', '10:01 AM'),
//                     _buildMessage(true, 'Sure, let’s get started.', '10:02 AM'),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.all(10.w),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Container(
//                         padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
//                         decoration: BoxDecoration(
//                           color: AppColors.primary,
//                           borderRadius: BorderRadius.circular(25.r),
//                         ),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: BodyText(
//                                 'Type a message...',
//                                 color: AppColors.textSecondary,
//                                 style: AppTextStyles.body.copyWith(fontSize: 14.sp),
//                               ),
//                             ),
//                             IconButton(
//                               icon: SvgPicture.asset('assets/icons/attach.svg', width: 20.w, height: 20.h, colorFilter: ColorFilter.mode(AppColors.textSecondary, BlendMode.srcIn)),
//                               onPressed: () {},
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: 10.w),
//                     Container(
//                       padding: EdgeInsets.all(10.w),
//                       decoration: BoxDecoration(
//                         color: AppColors.textPrimary,
//                         shape: BoxShape.circle,
//                       ),
//                       child: IconButton(
//                         icon: SvgPicture.asset('assets/icons/send.svg', width: 20.w, height: 20.h, colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn)),
//                         onPressed: () {},
//                         padding: EdgeInsets.zero,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildMessage(bool isSent, String text, String time) {
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: 5.h),
//       padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
//       alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         constraints: BoxConstraints(maxWidth: 0.7.sw),
//         padding: EdgeInsets.all(10.w),
//         decoration: BoxDecoration(
//           color: isSent ? AppColors.textPrimary : AppColors.primary,
//           borderRadius: BorderRadius.circular(12.r),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             BodyText(text, color: isSent ? AppColors.primary : AppColors.textPrimary),
//             SizedBox(height: 5.h),
//             BodyText(time, color: AppColors.textSecondary, style: AppTextStyles.body.copyWith(fontSize: 12.sp)),
//           ],
//         ),
//       ),
//     );
//   }
// }