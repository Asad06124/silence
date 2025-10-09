import 'dart:io';

import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';

class AppCameraController extends GetxController {
  final isCameraInitialized = false.obs;
  CameraController? cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      // Ask for permission
      final cameraPermission = await Permission.camera.request();
      if (!cameraPermission.isGranted) {
        Get.snackbar('Permission Denied', 'Camera permission is required');
        return;
      }

      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        Get.snackbar('Camera Error', 'No camera found on device');
        return;
      }

      // Initialize the selected camera
      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Error initializing camera', e.toString());
    }
  }

  /// 🔄 Safely switch front/back cameras
  Future<void> switchCamera() async {
    if (cameras == null || cameras!.length < 2) {
      Get.snackbar('Info', 'Only one camera available');
      return;
    }

    try {
      isCameraInitialized.value = false;

      // Dispose safely and wait before re-initializing
      await cameraController?.dispose();

      selectedCameraIndex =
          (selectedCameraIndex + 1) % cameras!.length; // toggle

      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController!.initialize();

      // Delay a bit before showing to avoid surface crash
      await Future.delayed(const Duration(milliseconds: 300));

      isCameraInitialized.value = true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to switch camera: $e');
      isCameraInitialized.value = false;
    }
  }

  Future<void> capturePhoto() async {
  if (!(cameraController?.value.isInitialized ?? false)) return;

  try {
    final XFile image = await cameraController!.takePicture();

    // Pass image to review screen controller
    final reviewController = Get.put(ReviewAndShareController());
    reviewController.setCapturedImage(File(image.path));

    // Navigate to review & share screen
    Get.to(() => const ReviewAndShareScreen());
  } catch (e) {
    Get.snackbar('Error', 'Failed to capture photo: $e');
  }
}


  /// 🖼️ Pick from gallery (for now, simple placeholder)
  Future<void> pickFromGallery() async {
    Get.snackbar('Info', 'Gallery feature coming soon');
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}
