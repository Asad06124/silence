import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';

// CRITICAL FIX: Convert to GetView to correctly bind controller to widget lifecycle.
// This ensures controller.onClose() runs when the screen is popped.
class CameraScreen extends GetView<AppCameraController> {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // FIX: Ensure the controller is registered if it hasn't been already.
    if (!Get.isRegistered<AppCameraController>()) {
      Get.put(AppCameraController());
    }

    // The 'controller' property is now automatically available via GetView.

    return Scaffold(
      body: Column(
        children: [
          // Header (Non-reactive)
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

          // Only the camera state check rebuilds this block (when initialized/disposed)
          Expanded(
            child: Obx(() {
              if (!controller.isCameraInitialized.value ||
                  controller.cameraController == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. STATIC CAMERA PREVIEW
                  // This is protected from constant rebuilds due to the surrounding Obx()
                  // only reacting to isCameraInitialized.
                  CameraPreview(controller.cameraController!),

                  // 2. Camera Switch Button (Isolated reactive element)
                  Positioned(
                    top: 10.h,
                    right: 25.w,
                    // Uses isProcessing to prevent double taps during switch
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

                  // 3. Gallery Button (Isolated reactive element)
                  Positioned(
                    left: 40.w,
                    bottom: 35.h,
                    child: Obx(
                      () => GestureDetector(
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
                  ),

                  // 4. Recording Indicator (Correctly Isolated Obx)
                  _buildRecordingIndicator(controller),

                  // 5. Capture/Record Button (Correctly Isolated Obx)
                  _buildCaptureButton(context, controller),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingIndicator(AppCameraController controller) {
    // This Obx only reacts to isRecording and recordingDuration changes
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

  Widget _buildCaptureButton(
    BuildContext context,
    AppCameraController controller,
  ) {
    // This Obx only reacts to isRecording and isProcessing changes
    return Positioned(
      left: (MediaQuery.of(context).size.width - 80.w) / 2,
      bottom: 20.h,
      child: Obx(() {
        final isRecording = controller.isRecording.value;
        final isProcessing = controller.isProcessing.value;

        return GestureDetector(
          onTap: isProcessing ? null : controller.capturePhoto,
          onLongPress: isProcessing ? null : controller.startVideoRecording,
          onLongPressUp: isProcessing ? null : controller.stopVideoRecording,
          behavior: HitTestBehavior.opaque,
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
}
