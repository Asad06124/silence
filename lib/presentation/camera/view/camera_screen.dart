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
    // Get controller via Get.find() because it's provided by Binding
     final AppCameraController controller =
        Get.put(AppCameraController(), permanent: true);

    return Scaffold(
      body: Column(
        children: [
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
          Expanded(
            child: Obx(() {
              if (!controller.isCameraInitialized.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(controller.cameraController!),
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
                  // Recording indicator
                  Obx(() {
                    if (!controller.isRecording.value) return const SizedBox.shrink();
                    return Positioned(
                      top: 20.h,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 12.w,
                            height: 12.w,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "${controller.recordingDuration.value}s",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  // Capture/record button
                  Positioned(
                    left: (MediaQuery.of(context).size.width - 80.w) / 2,
                    bottom: 20.h,
                    child: GestureDetector(
                      onTap: controller.capturePhoto,
                      onLongPress: controller.startVideoRecording,
                      onLongPressUp: controller.stopVideoRecording,
                      behavior: HitTestBehavior.opaque,
                      child: Obx(() => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: controller.isRecording.value ? 85.w : 70.w,
                            height: controller.isRecording.value ? 85.w : 70.w,
                            decoration: BoxDecoration(
                              color: controller.isRecording.value
                                  ? Colors.red.withOpacity(0.8)
                                  : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.7),
                                width: 3,
                              ),
                            ),
                            child: Icon(
                              controller.isRecording.value
                                  ? Icons.stop
                                  : Icons.camera_alt,
                              color: controller.isRecording.value
                                  ? Colors.white
                                  : AppColors.primary,
                              size: 32.w,
                            ),
                          )),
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
