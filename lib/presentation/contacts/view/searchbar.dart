// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:silence/core/theme/app_colors.dart';

// class SearchBarWidget extends StatelessWidget {
//   const SearchBarWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       // Padding is added for a cleaner layout if this widget is used on its own
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
//       child: Container(
//         height: 45.h,
//         // The BoxDecoration defines the shape, background, and shadow
//         decoration: BoxDecoration(
//           color: Color(0xE5E7EB), // #E5E7EB on top
//           borderRadius: BorderRadius.circular(12.r),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.textDark.withOpacity(0.05),
//               blurRadius: 4.r,
//               offset: Offset(0, 2.r),
//             )
//           ],
//         ),
//         padding: EdgeInsets.symmetric(horizontal: 12.w),
//         child: Row(
//           children: [
//             // The search icon
//             Icon(Icons.search, color: AppColors.textSecondary, size: 20.sp),
//             SizedBox(width: 8.w),
//             // The expandable text field
//             Expanded(
//               child: TextField(
//                 decoration: InputDecoration(
//                   hintText: "Search Contacts...",
//                   hintStyle: TextStyle(
//                     color: AppColors.textSecondary,
//                     fontSize: 14.sp,
//                   ),
//                   // Removes the default border
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
