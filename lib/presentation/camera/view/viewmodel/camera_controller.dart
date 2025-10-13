import 'dart:io';
import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/review_video_and_share_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';

class AppCameraController extends GetxController with WidgetsBindingObserver {
  final isProcessing = false.obs;
  final isCameraInitialized = false.obs;
  final isRecording = false.obs;
  final recordingDuration = 0.obs;

  CameraController? cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onReady() {
    super.onReady();
    if (!isCameraInitialized.value) {
      _initCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (cameraController == null || !cameraController!.value.isInitialized) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _safeDisposeController();
    } 
    else if (state == AppLifecycleState.resumed) {
      if (!isCameraInitialized.value) _initCamera();
    }
  }

  Future<void> _safeDisposeController() async {
    _timer?.cancel();
    isRecording.value = false;

    if (cameraController != null) {
      if (cameraController!.value.isRecordingVideo) {
        try {
          await cameraController!.stopVideoRecording();
        } catch (_) {}
      }

      try {
        await cameraController!.dispose();
      } catch (_) {
        print("Camera dispose error: $e");
      }

      cameraController = null;
      isCameraInitialized.value = false;
    }
  }

  Future<void> _initCamera() async {
    if (isProcessing.value) return;
    isProcessing.value = true;

    try {
      final cameraPermission = await Permission.camera.request();
      final micPermission = await Permission.microphone.request();

      if (!cameraPermission.isGranted || !micPermission.isGranted) {
        Get.snackbar('Permission Denied', 'Camera & microphone required',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      cameras ??= await availableCameras();
      if (cameras!.isEmpty) {
        Get.snackbar('Camera Error', 'No camera found', snackPosition: SnackPosition.BOTTOM);
        return;
      }

      await _safeDisposeController();

      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.medium,
        enableAudio: true,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Camera Init Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }
// Add this method inside AppCameraController
void onResumed() {
  if (!isCameraInitialized.value && !isProcessing.value) {
    _initCamera();
  }
}

  Future<void> switchCamera() async {
    if (isProcessing.value || isRecording.value || cameras == null || cameras!.length < 2) return;

    isProcessing.value = true;
    isCameraInitialized.value = false;

    try {
      await _safeDisposeController();
      selectedCameraIndex = (selectedCameraIndex + 1) % cameras!.length;
      cameraController = CameraController(cameras![selectedCameraIndex], ResolutionPreset.medium, enableAudio: true);
      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Switch Camera Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> capturePhoto() async {
    if (isProcessing.value || !(cameraController?.value.isInitialized ?? false) || isRecording.value) return;

    isProcessing.value = true;
    try {
      final XFile image = await cameraController!.takePicture();
      final reviewController = Get.put(ReviewAndShareController());
      reviewController.setCapturedImage(File(image.path));
      Get.to(() => const ReviewAndShareScreen());
    } catch (e) {
      Get.snackbar('Capture Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> startVideoRecording() async {
    if (isProcessing.value || !(cameraController?.value.isInitialized ?? false) || isRecording.value) return;

    isProcessing.value = true;
    try {
      await cameraController!.startVideoRecording();
      isRecording.value = true;
      recordingDuration.value = 0;

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordingDuration.value++;
      });
    } catch (e) {
      isRecording.value = false;
      _timer?.cancel();
      Get.snackbar('Recording Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> stopVideoRecording() async {
    if (isProcessing.value || !isRecording.value) return;

    isProcessing.value = true;
    _timer?.cancel();

    try {
      final XFile video = await cameraController!.stopVideoRecording();
      isRecording.value = false;

      final videoController = Get.put(ReviewVideoAndShareController());
      videoController.setCapturedVideo(File(video.path));

      Get.to(() => const ReviewVideoAndShareScreen());
    } catch (e) {
      Get.snackbar('Stop Recording Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> pickFromGallery() async {
    if (isProcessing.value) return;
    isProcessing.value = true;

    try {
      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery access required', snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final result = await FilePicker.platform.pickFiles(type: FileType.media, allowMultiple: false);

      if (result == null || result.files.isEmpty || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final ext = result.files.single.extension?.toLowerCase();
      final isVideo = ['mp4', 'mov', 'avi', 'mkv', 'webm', 'flv', 'wmv'].contains(ext);

      if (isVideo) {
        final videoController = Get.put(ReviewVideoAndShareController());
        videoController.setCapturedVideo(file);
        Get.to(() => const ReviewVideoAndShareScreen());
      } else {
        final reviewController = Get.put(ReviewAndShareController());
        reviewController.setCapturedImage(file);
        Get.to(() => const ReviewAndShareScreen());
      }
    } catch (e) {
      Get.snackbar('Gallery Pick Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _safeDisposeController();
    super.onClose();
  }
}
