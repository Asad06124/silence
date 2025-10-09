import 'dart:io';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AppCameraController extends GetxController {
  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  RxBool isCameraInitialized = false.obs;
  int selectedCameraIndex = 0;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        Get.snackbar('Permission Denied', 'Camera permission is required.');
        return;
      }

      cameras = await availableCameras();
      if (cameras.isEmpty) {
        Get.snackbar('Error', 'No camera found');
        return;
      }

      cameraController = CameraController(
        cameras[selectedCameraIndex],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      Get.snackbar('Error', 'Error initializing camera: $e');
    }
  }

  /// Switch front/back camera
  Future<void> switchCamera() async {
    if (cameras.isEmpty) return;

    selectedCameraIndex = (selectedCameraIndex + 1) % cameras.length;

    await cameraController?.dispose();
    cameraController = CameraController(
      cameras[selectedCameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await cameraController!.initialize();
    isCameraInitialized.value = true;
  }

  /// Capture a photo
  Future<void> capturePhoto() async {
    if (!cameraController!.value.isInitialized) return;

    try {
      final XFile image = await cameraController!.takePicture();
      Get.snackbar('Photo Captured', 'Saved to: ${image.path}');
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture photo: $e');
    }
  }

  /// Pick image from gallery
  Future<void> pickFromGallery() async {
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      Get.snackbar('Permission Denied', 'Gallery access required.');
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        Get.snackbar('Image Selected', 'Path: ${image.path}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image: $e');
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}
