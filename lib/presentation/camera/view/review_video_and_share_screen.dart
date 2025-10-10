import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';

class ReviewVideoAndShareScreen extends StatelessWidget {
  const ReviewVideoAndShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReviewVideoAndShareController());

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
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 10.h),
                      child: Row(
                        children: [
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/icons/close_icon.svg',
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

          // 🔹 Video Preview Area (replaces image)
          SizedBox(
            height: 500.h,
            child: Obx(() {
              if (controller.isVideoInitialized.isFalse ||
                  controller.capturedVideo.value == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: VideoPlayer(controller.videoPlayerController!),
                  ),
                  // Play / pause overlay
                  GestureDetector(
                    onTap: () {
                      if (controller.videoPlayerController!.value.isPlaying) {
                        controller.videoPlayerController!.pause();
                      } else {
                        controller.videoPlayerController!.play();
                      }
                    },
                    child: Center(
                      child: SvgPicture.asset(
                        controller.videoPlayerController!.value.isPlaying
                            ? 'assets/icons/pause_icon.svg'
                            : 'assets/icons/play_icon.svg',
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                        width: 60.sp,
                        height: 60.sp,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),

          SizedBox(height: 18.h),

          // Progress bar (static visual from your UI)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 74.w),
            child: SizedBox(
              height: 32.h,
              width: 394.w,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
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
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      width: 147.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.r),
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 12.h,
                    child: Text(
                      '00:15',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 12.h,
                    child: Text(
                      '01:30',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 147.w - (16.w / 2),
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

          // Bottom Icons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 30.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: controller.retakeVideo,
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
                GestureDetector(
                  onTap: () {
                    Get.snackbar('Video', 'Video confirmed for sharing!');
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
