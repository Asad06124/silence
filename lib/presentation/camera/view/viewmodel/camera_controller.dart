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

  /// Initialize camera and request permissions
  Future<void> _initCamera() async {
    try {
      // Request camera permission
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

  /// Switch between front and back camera
  Future<void> switchCamera() async {
    if (cameras == null || cameras!.length < 2) {
      Get.snackbar('Info', 'Only one camera available');
      return;
    }

    try {
      isCameraInitialized.value = false;
      await cameraController?.dispose();

      selectedCameraIndex = (selectedCameraIndex + 1) % cameras!.length;

      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController!.initialize();
      await Future.delayed(const Duration(milliseconds: 300));

      isCameraInitialized.value = true;
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Error', 'Failed to switch camera: $e');
    }
  }

  /// Capture photo and go to review screen
  Future<void> capturePhoto() async {
    if (!(cameraController?.value.isInitialized ?? false)) return;

    try {
      final XFile image = await cameraController!.takePicture();

      // Pass image to review controller
      final reviewController = Get.put(ReviewAndShareController());
      reviewController.setCapturedImage(File(image.path));

      // Navigate to Review & Share screen
      Get.to(() => const ReviewAndShareScreen());
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture photo: $e');
    }
  }

  /// Placeholder for gallery
  Future<void> pickFromGallery() async {
    Get.snackbar('Info', 'Gallery picker coming soon');
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}
