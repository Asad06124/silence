import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppCameraController controller = Get.put(AppCameraController());

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            height: 130.h,
            color: AppColors.primary,
            padding: EdgeInsets.only(left: 20.w, top: 60.h),
            alignment: Alignment.centerLeft,
            child: Text(
              'Take The Photo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Camera preview section
          Expanded(
            child: Obx(() {
              if (!controller.isCameraInitialized.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Camera live preview
                  CameraPreview(controller.cameraController!),

                  // Switch camera
                  Positioned(
                    top: 10.h,
                    right: 25.w,
                    child: GestureDetector(
                      onTap: controller.switchCamera,
                      child: CircleAvatar(
                        radius: 22.r,
                        backgroundColor: Colors.white,
                        child: SvgPicture.asset(
                          'assets/icons/cameraswitch.svg',
                          width: 36.w,
                          height: 36.h,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  // Gallery icon
                  Positioned(
                    left: 40.w,
                    bottom: 35.h,
                    child: GestureDetector(
                      onTap: controller.pickFromGallery,
                      child: SvgPicture.asset(
                        'assets/icons/gallery_icon.svg',
                        width: 40.w,
                        height: 40.h,
                      ),
                    ),
                  ),

                  // Capture button
                  Positioned(
                    left: (MediaQuery.of(context).size.width - 65.w) / 2,
                    bottom: 20.h,
                    child: GestureDetector(
                      onTap: controller.capturePhoto,
                      child: SvgPicture.asset(
                        'assets/icons/camera_capture.svg',
                        width: 65.w,
                        height: 65.h,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
