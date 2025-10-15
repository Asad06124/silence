import 'dart:io';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';
import 'package:video_player/video_player.dart';

class ReviewVideoAndShareScreen extends StatelessWidget {
  const ReviewVideoAndShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReviewVideoAndShareController());
    final arg = Get.arguments;
    if (arg != null) {
      final file = arg is String ? File(arg) : arg as File;
      controller.setCapturedVideo(file);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Column(
            children: [
              // 🔹 Header
              SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/icons/close_icon.svg',
                          colorFilter: const ColorFilter.mode(
                              Colors.white, BlendMode.srcIn),
                          width: 22.sp,
                          height: 22.sp,
                        ),
                        onPressed: controller.retakeVideo,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            easy.tr('review_video_share'),
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      SizedBox(width: 40.w), // keeps title centered
                    ],
                  ),
                ),
              ),

              // 🔹 Video area
              Expanded(
                child: Obx(() {
                  if (!controller.isVideoInitialized.value) {
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.white));
                  }
                  return Center(
                    child: AspectRatio(
                      aspectRatio:
                          controller.videoPlayerController!.value.aspectRatio,
                      child: VideoPlayer(controller.videoPlayerController!),
                    ),
                  );
                }),
              ),

              // 🔹 Bottom action buttons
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
                              Colors.white, BlendMode.srcIn),
                          width: 24.sp,
                          height: 24.sp,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await controller.confirmMedia();
                      },
                      child: CircleAvatar(
                        radius: 30.r,
                        backgroundColor: AppColors.primary,
                        child: SvgPicture.asset(
                          'assets/icons/tick_icon.svg',
                          colorFilter: const ColorFilter.mode(
                              Colors.white, BlendMode.srcIn),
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

          // 🔹 Uploading Overlay
          Obx(() {
            if (controller.isUploading.value) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}
