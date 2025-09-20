import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ReviewVideoAndShareScreen extends StatelessWidget {
  const ReviewVideoAndShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Back icon
                    Padding(
                      padding: EdgeInsets.only(top: 10.h),
                      child: Row(
                        children: [
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/icons/close_icon.svg', // Placeholder for cross SVG
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                              width: 16.sp,
                              height: 16.sp,
                            ),
                            onPressed: () => Get.back(),
                          ),
                        ],
                      ),
                    ),
                    // Title
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: SubHeadingDm16(
                        fontSize: 20.sp,
                        'Review Video & Share',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Image Container with SVG overlay
          SizedBox(
            height: 500.h,
            child: Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/review_image.png',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(
                          'Review Video Image Not Found',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.black,
                          ),
                        ),
                      );
                    },
                  ),
                  Center(
                    child: SvgPicture.asset(
                      'assets/icons/play_icon.svg',
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      width: 60.sp,
                      height: 60.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 18.h),

          // Video Duration Bar with corrected layout
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 74.w),
            child: SizedBox(
              height:
                  32.h, // Expanded height to hold text and bar without clipping
              width: 394.w,
              child: Stack(
                clipBehavior:
                    Clip.none, // Allows children to overflow the parent
                children: [
                  // Progress Bar
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      height: 8.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.r),
                        color: const Color(0xFFC2ABEF),
                      ),
                    ),
                  ),
                  // Played portion
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      width: 147.w, // 50% played as an example
                      height: 8.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.r),
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  // Current Time
                  Positioned(
                    left: 0,
                    bottom: 12.h, // Positioned above the bar
                    child: Text(
                      '00:15',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Total Time
                  Positioned(
                    right: 0,
                    bottom: 12.h, // Positioned above the bar
                    child: Text(
                      '01:30',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // The moving dot
                  Positioned(
                    left:
                        147.w -
                        (16.w /
                            2), // Position at end of played portion, centered
                    bottom: -2.9,
                    child: Container(
                      width: 16.w,
                      height: 16.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFC4C4C4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 2.w,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Icons Row with increased spacing
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 30.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left Cross Icon
                GestureDetector(
                  onTap: () {},
                  child: CircleAvatar(
                    radius: 30.r,
                    backgroundColor: const Color(0xFFF21707),
                    child: SvgPicture.asset(
                      'assets/icons/close_icon.svg',
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      width: 24.sp,
                      height: 24.sp,
                    ),
                  ),
                ),
                // Right Tick Icon
                GestureDetector(
                  onTap: () {
                    //Get.toNamed('/videogallery');
                  },
                  child: CircleAvatar(
                    radius: 30.r,
                    backgroundColor: AppColors.primary,
                    child: SvgPicture.asset(
                      'assets/icons/tick_icon.svg',
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      width: 24.sp,
                      height: 24.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
