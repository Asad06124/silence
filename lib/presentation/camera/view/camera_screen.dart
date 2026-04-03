import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'dart:developer' as developer;

class CameraScreen extends GetView<AppCameraController> {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure camera is ready after frame build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      developer.log(
        'Post-frame callback: Checking camera state',
        name: 'CameraScreen',
      );
      // Only reinitialize if the camera is not ready
      if (!controller.isCameraInitialized.value ||
          controller.cameraController == null) {
        controller.onResumed();
      }
    });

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
              easy.tr('take_photo'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Camera Preview
          Expanded(
            child: Obx(() {
              if (!controller.isCameraInitialized.value ||
                  controller.cameraController == null) {
                return Container(
                  color: Colors.black,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16.h),
                      Text(
  controller.initializationFailed.value
      ? easy.tr('camera_failed_to_initialize')
      : easy.tr('initializing_camera'),
  style: TextStyle(
    color: Colors.white,
    fontSize: 16.sp,
  ),
),

                        if (controller.initializationFailed.value) ...[
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () {
                              developer.log(
                                'Retry button pressed',
                                name: 'CameraScreen',
                              );
                              controller
                                  .retryCameraInitialization(); // Updated to public method
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 10.h,
                              ),
                            ),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedOpacity(
                    opacity: controller.isCameraInitialized.value ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: CameraPreview(controller.cameraController!),
                  ),

                  Positioned(
                    top: 10.h,
                    right: 25.w,
                    child: Obx(
                      () => GestureDetector(
                        onTap: controller.isProcessing.value
                            ? null
                            : controller.switchCamera,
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
                  ),
                  Positioned(
                    left: 40.w,
                    bottom: 35.h,
                    child: GestureDetector(
                      onTap: controller.isProcessing.value
                          ? null
                          : controller.pickFromGallery,
                      child: SvgPicture.asset(
                        'assets/icons/gallery_icon.svg',
                        width: 40.w,
                        height: 40.h,
                      ),
                    ),
                  ),
                  _buildCaptureButton(context, controller),
                  _buildRecordingIndicator(controller),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton(
    BuildContext context,
    AppCameraController controller,
  ) {
    return Positioned(
      left: (MediaQuery.of(context).size.width - 70.w) / 2,
      bottom: 20.h,
      child: Obx(() {
        final isRecording = controller.isRecording.value;
        final isProcessing = controller.isProcessing.value;

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) {
            if (isProcessing) return;
            controller.handlePressStart();
          },
          onPointerUp: (_) {
            if (isProcessing) return;
            controller.handlePressEnd();
          },
          onPointerCancel: (_) {
            if (isProcessing) return;
            controller.handlePressEnd();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isRecording ? 85.w : 70.w,
            height: isRecording ? 85.w : 70.w,
            decoration: BoxDecoration(
              color: isRecording ? Colors.red.withOpacity(0.8) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.7),
                width: 3,
              ),
            ),
            child: Icon(
              isProcessing
                  ? Icons.hourglass_empty
                  : isRecording
                  ? Icons.stop
                  : Icons.camera_alt,
              color: isRecording ? Colors.white : AppColors.primary,
              size: 32.w,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRecordingIndicator(AppCameraController controller) {
    return Obx(() {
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
    });
  }
}
