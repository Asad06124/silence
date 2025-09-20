import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ReviewAndShareScreen extends StatelessWidget {
  const ReviewAndShareScreen({super.key});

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
                        'Review & Share',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Image Container
          Expanded(
            child: Image.asset(
              'assets/images/review_image.png',
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Text(
                    'Review Image Not Found',
                    style: TextStyle(fontSize: 16.sp, color: Colors.black),
                  ),
                );
              },
            ),
          ),

          // Bottom Icons Row with increased spacing
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 60.w, // Increased horizontal padding
              vertical: 30.h, // Increased vertical padding
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween, // Distributes space between
              children: [
                // Left Cross Icon
                GestureDetector(
                  onTap: () {},
                  child: CircleAvatar(
                    radius: 30.r,
                    backgroundColor: const Color(0xFFF21707),
                    child: SvgPicture.asset(
                      'assets/icons/close_icon.svg', // Placeholder for cross SVG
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
                  onTap: () {},
                  child: CircleAvatar(
                    radius: 30.r,
                    backgroundColor: AppColors.primary,
                    child: SvgPicture.asset(
                      'assets/icons/tick_icon.svg', // Placeholder for tick SVG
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
