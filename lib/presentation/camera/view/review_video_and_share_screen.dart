// lib/presentation/camera/view/review_video_and_share_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';
import 'package:video_player/video_player.dart';

class ReviewVideoAndShareScreen extends StatelessWidget {
  const ReviewVideoAndShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Try to reuse existing controller if available, otherwise put new
    final controller = Get.isRegistered<ReviewVideoAndShareController>()
        ? Get.find<ReviewVideoAndShareController>()
        : Get.put(ReviewVideoAndShareController());

    // If file was passed as argument (path string), set it
    final arg = Get.arguments;
    if (arg != null) {
      if (arg is String) {
        final file = File(arg);
        // If controller has no captured video or different path, set it
        if (controller.capturedVideo.value == null || controller.capturedVideo.value!.path != file.path) {
          controller.setCapturedVideo(file);
        }
      } else if (arg is File) {
        if (controller.capturedVideo.value == null || controller.capturedVideo.value!.path != arg.path) {
          controller.setCapturedVideo(arg);
        }
      }
    }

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
                            onPressed: () {
                              controller.retakeVideo();
                            },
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

          // Video Preview Area
          Expanded(
            child: Obx(() {
              if (controller.isVideoInitialized.isFalse || controller.capturedVideo.value == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: AspectRatio(
                      aspectRatio: controller.videoPlayerController!.value.aspectRatio,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: VideoPlayer(controller.videoPlayerController!),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (controller.videoPlayerController!.value.isPlaying) {
                        controller.videoPlayerController!.pause();
                      } else {
                        controller.videoPlayerController!.play();
                      }
                    },
                    child: Center(
                      child: Obx(() {
                        final isPlaying = controller.videoPlayerController?.value.isPlaying ?? false;
                        return SvgPicture.asset(
                          isPlaying ? 'assets/icons/pause_icon.svg' : 'assets/icons/play_icon.svg',
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                          width: 60.sp,
                          height: 60.sp,
                        );
                      }),
                    ),
                  ),
                ],
              );
            }),
          ),

          SizedBox(height: 20.h),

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
                  // Confirm video: Save to gallery + upload to Firestore
                  onTap: () async {
                    await controller.confirmMedia();
                    // Close review screen after confirm
                    if (Get.isOverlaysOpen) {}
                    Get.back();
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
