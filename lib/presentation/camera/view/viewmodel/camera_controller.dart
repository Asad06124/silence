import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/review_video_and_share_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';

class AppCameraController extends GetxController {
  final isCameraInitialized = false.obs;
  final isRecording = false.obs;
  final recordingDuration = 0.obs; // seconds elapsed for video recording

  CameraController? cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  /// Initialize camera and request permissions
  Future<void> _initCamera() async {
    try {
      final cameraPermission = await Permission.camera.request();
      final micPermission = await Permission.microphone.request();

      if (!cameraPermission.isGranted || !micPermission.isGranted) {
        Get.snackbar('Permission Denied', 'Camera and microphone permissions are required');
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
        enableAudio: true,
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
        enableAudio: true,
      );

      await cameraController!.initialize();
      await Future.delayed(const Duration(milliseconds: 300));

      isCameraInitialized.value = true;
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Error', 'Failed to switch camera: $e');
    }
  }

  /// 📸 Capture photo on single tap
  Future<void> capturePhoto() async {
    if (!(cameraController?.value.isInitialized ?? false)) return;
    if (isRecording.value) return; // avoid conflict while recording

    try {
      final XFile image = await cameraController!.takePicture();

      final reviewController = Get.put(ReviewAndShareController());
      reviewController.setCapturedImage(File(image.path));

      Get.to(() => const ReviewAndShareScreen());
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture photo: $e');
    }
  }

  /// 🎥 Start recording on long press hold
  Future<void> startVideoRecording() async {
    if (!(cameraController?.value.isInitialized ?? false)) return;
    if (isRecording.value) return;

    try {
      await cameraController!.startVideoRecording();
      isRecording.value = true;
      recordingDuration.value = 0;

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordingDuration.value++;
      });
    } catch (e) {
      isRecording.value = false;
      Get.snackbar('Error', 'Failed to start recording: $e');
    }
  }

  /// 🛑 Stop recording on release
  Future<void> stopVideoRecording() async {
    if (!isRecording.value) return;

    try {
      final XFile video = await cameraController!.stopVideoRecording();
      _timer?.cancel();
      isRecording.value = false;

      final videoController = Get.put(ReviewVideoAndShareController());
      videoController.setCapturedVideo(File(video.path));

      Get.to(() => const ReviewVideoAndShareScreen());
    } catch (e) {
      isRecording.value = false;
      _timer?.cancel();
      Get.snackbar('Error', 'Failed to stop recording: $e');
    }
  }

  /// 🖼 Pick image or video from gallery (shows both)
  Future<void> pickFromGallery() async {
    try {
      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery access is required');
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.media, // allows both images & videos
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = File(result.files.single.path!);
      final ext = result.files.single.extension?.toLowerCase();

      final isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(ext);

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
      Get.snackbar('Error', 'Failed to pick from gallery: $e');
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    _timer?.cancel();
    super.onClose();
  }
}
