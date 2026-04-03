import 'dart:io';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';

class ReviewAndShareScreen extends StatelessWidget {
  const ReviewAndShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReviewAndShareController>();

    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: Column(
        children: [
          // 🔹 Header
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
                            onPressed: () => controller.retakePhoto(),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: SubHeadingDm16(
                        easy.tr('review_share'),
                        color: Colors.white,
                        fontSize: 20.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🔹 Image Container
          Expanded(
            child: Obx(() {
              final imageFile = controller.capturedImage.value;
              if (imageFile == null) {
                return Center(
                  child: Text(
                    easy.tr('no_image_captured'),
                    style: TextStyle(fontSize: 16.sp, color: Colors.black),
                  ),
                );
              }
              return Image.file(
                imageFile,
                fit: BoxFit.cover,
                width: double.infinity,
              );
            }),
          ),

          // 🔹 Bottom Buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 30.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ❌ Retake
                GestureDetector(
                  onTap: controller.retakePhoto,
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

                // ✅ Confirm
                Obx(() {
                  return GestureDetector(
                    onTap: controller.isUploading.value
                        ? null
                        : controller.confirmPhoto,
                    child: CircleAvatar(
                      radius: 30.r,
                      backgroundColor: controller.isUploading.value
                          ? Colors.grey
                          : AppColors.primary,
                      child: controller.isUploading.value
                          ? const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2)
                          : SvgPicture.asset(
                              'assets/icons/tick_icon.svg',
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                              width: 24.sp,
                              height: 24.sp,
                            ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
