import 'dart:io';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/app_colors.dart';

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
      backgroundColor: Colors.white, // ✅ lower side white
      body: Stack(
        children: [
          Column(
            children: [
              // 🔹 HEADER — now primary color
              Container(
                color: AppColors.primary,
                padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/icons/close_icon.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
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
                      SizedBox(width: 40.w), // keep title centered
                    ],
                  ),
                ),
              ),

              // 🔹 Video area (black background)
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: Obx(() {
                    if (!controller.isVideoInitialized.value) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    return Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Center(
                          child: AspectRatio(
                            aspectRatio: controller.videoPlayerController!.value.aspectRatio,
                            child: VideoPlayer(controller.videoPlayerController!),
                          ),
                        ),

                        // 🔹 Custom progress bar
                        Obx(() {
                          final position = controller.position.value;
                          final duration = controller.duration.value;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Slider(
                                activeColor: AppColors.primary,
                                inactiveColor: Colors.white38,
                                min: 0,
                                max: duration.inMilliseconds.toDouble(),
                                value: position.inMilliseconds
                                    .clamp(0, duration.inMilliseconds)
                                    .toDouble(),
                                onChanged: (v) {
                                  controller.seekTo(Duration(milliseconds: v.toInt()));
                                },
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDuration(position),
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                    Text(
                                      _formatDuration(duration),
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 10.h),
                            ],
                          );
                        }),
                      ],
                    );
                  }),
                ),
              ),

              // 🔹 Bottom white buttons area
              Container(
                color: Colors.white,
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
                      onTap: () async => await controller.confirmMedia(),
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

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }
}
