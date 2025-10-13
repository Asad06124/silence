import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';

class CameraScreen extends GetView<AppCameraController> {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure camera is ready after frame build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.onResumed();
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
              'Take The Photo',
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
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  // ✅ Camera Preview
                  CameraPreview(controller.cameraController!),

                  // ✅ Switch Camera Button
                  Positioned(
                    top: 10.h,
                    right: 25.w,
                    child: Obx(() => GestureDetector(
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
                        )),
                  ),

                  // ✅ Gallery Button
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

                  // ✅ Capture / Record Button
                  _buildCaptureButton(context, controller),

                  // ✅ Recording Indicator
                  _buildRecordingIndicator(controller),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // inside CameraScreen class: update the _buildCaptureButton method
Widget _buildCaptureButton(
    BuildContext context, AppCameraController controller) {
  return Positioned(
    left: (MediaQuery.of(context).size.width - 70.w) / 2,
    bottom: 20.h,
    child: Obx(() {
      final isRecording = controller.isRecording.value;
      final isProcessing = controller.isProcessing.value;

      // Use Listener for pointer events and delegate press behavior to controller
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          if (isProcessing) return;
          // start detection (tap vs hold)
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
            border:
                Border.all(color: Colors.white.withOpacity(0.7), width: 3),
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
