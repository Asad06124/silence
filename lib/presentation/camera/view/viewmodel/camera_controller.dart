// lib/presentation/camera/view/viewmodel/camera_controller.dart
import 'dart:async';
import 'dart:io';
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

  // NEW: for press-duration handling
  Timer? _pressTimer;
  bool _recordingStartedFromPress = false;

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
    // If camera isn't initialized we won't do anything
    if (cameraController == null) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _safeDisposeController();
    } else if (state == AppLifecycleState.resumed) {
      if (!isCameraInitialized.value) _initCamera();
    }
  }

  Future<void> _safeDisposeController() async {
    _timer?.cancel();
    recordingDuration.value = 0;
    isRecording.value = false;

    _pressTimer?.cancel();
    _recordingStartedFromPress = false;

    if (cameraController != null) {
      try {
        if (cameraController!.value.isRecordingVideo) {
          await cameraController!.stopVideoRecording();
        }
      } catch (_) {}

      try {
        await cameraController!.dispose();
      } catch (_) {}
      cameraController = null;
    }
    isCameraInitialized.value = false;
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
      if (cameras == null || cameras!.isEmpty) {
        Get.snackbar('Camera Error', 'No camera found', snackPosition: SnackPosition.BOTTOM);
        return;
      }

      await _safeDisposeController();

      // Use a higher resolution preset for better quality
      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.veryHigh,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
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

  // Public helper - when returning to screen call this to ensure camera present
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
      cameraController = CameraController(cameras![selectedCameraIndex], ResolutionPreset.max, enableAudio: true, imageFormatGroup: ImageFormatGroup.yuv420);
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
      Get.to(() => const ReviewAndShareScreen(), arguments: image.path);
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

      _recordingStartedFromPress = true;
    } catch (e) {
      isRecording.value = false;
      _timer?.cancel();
      Get.snackbar('Recording Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  // Modified: allow stop to run even if isProcessing is true; only require there is an active recording.
  Future<void> stopVideoRecording() async {
    if (!isRecording.value) return;
    // don't early-return on isProcessing here; stopping must be allowed even if processing flag momentarily true
    isProcessing.value = true;
    _timer?.cancel();

    try {
      final XFile video = await cameraController!.stopVideoRecording();
      isRecording.value = false;

      // Ensure file is finalized and exists
      final file = File(video.path);
      if (!await file.exists() || file.path.endsWith('.temp')) {
        Get.snackbar(
          'Video Error',
          'Invalid or incomplete video file. Please try recording again.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Add small delay to ensure file system flushes data completely
      await Future.delayed(const Duration(milliseconds: 300));

      final videoController = Get.put(ReviewVideoAndShareController());
      videoController.setCapturedVideo(file);
      Get.to(() => const ReviewVideoAndShareScreen(), arguments: file.path);

    } catch (e) {
      Get.snackbar('Stop Recording Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
      recordingDuration.value = 0;
      _recordingStartedFromPress = false;
    }
  }

  /// NEW: These two methods implement the press-duration behavior used by the UI.
  /// - call on pointer down
  void handlePressStart() {
    // ignore if already recording
    if (isRecording.value || isProcessing.value) return;

    // short timeout to differentiate tap vs hold
    _pressTimer?.cancel();
    _pressTimer = Timer(const Duration(milliseconds: 200), () async {
      // timer fired => it's a long press => start video
      await startVideoRecording();
    });
  }

  /// - call on pointer up / cancel
  void handlePressEnd() {
    // if timer still active (i.e. user released quickly) treat as tap/photo
    if (_pressTimer != null && _pressTimer!.isActive) {
      _pressTimer!.cancel();
      _pressTimer = null;
      // quick tap -> capture photo
      capturePhoto();
      return;
    }

    // else, if video was started by press, stop it
    if (isRecording.value && _recordingStartedFromPress) {
      stopVideoRecording();
    } else {
      // ensure any stale timer cleaned up
      _pressTimer?.cancel();
      _pressTimer = null;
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
        Get.to(() => const ReviewVideoAndShareScreen(), arguments: file.path);
      } else {
        final reviewController = Get.put(ReviewAndShareController());
        reviewController.setCapturedImage(file);
        Get.to(() => const ReviewAndShareScreen(), arguments: file.path);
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
