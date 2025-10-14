// camera_controller.dart
import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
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

  // Press-duration logic
  Timer? _pressTimer;
  bool _recordingStartedFromPress = false;

  // Config
  static const Duration longPressThreshold = Duration(milliseconds: 200);
  static const int fileFinalizeRetries = 8;
  static const Duration fileFinalizeRetryDelay = Duration(milliseconds: 300);
  static const int minFileSizeBytes = 1024; // 1 KB minimal sanity check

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

  void onResumed() {
    if (!isCameraInitialized.value && !isProcessing.value) {
      _initCamera();
    }
  }

  Future<void> switchCamera() async {
    if (isProcessing.value || isRecording.value || cameras == null || (cameras?.length ?? 0) < 2) return;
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
      // Note: Some camera plugin versions return after streaming begins. We rely on stopVideoRecording to obtain final file.
      isRecording.value = true;
      recordingDuration.value = 0;

      _timer?.cancel();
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

  /// Robust stop: wait until file is written & non-empty, copy to app folder, save to gallery, then navigate.
 // Add this helper near top of class (if not present)
void _log(String tag, String msg) {
  // Use debugPrint so it shows in flutter logs; in release it's no-op-ish.
  debugPrint('APP_CAMERA: [$tag] $msg');
}

Future<void> stopVideoRecording() async {
  if (!isRecording.value) {
    _log('stopVideoRecording', 'called but not recording -> ignoring');
    return;
  }

  // We intentionally set isProcessing true here to block other triggers.
  isProcessing.value = true;
  _timer?.cancel();

  XFile? recordedXFile;
  try {
    _log('stopVideoRecording', 'calling cameraController.stopVideoRecording()');
    recordedXFile = await cameraController!.stopVideoRecording();
    _log('stopVideoRecording', 'stopVideoRecording returned XFile: ${recordedXFile?.path}');
  } catch (e) {
    _log('stopVideoRecording', 'first stop failed: $e, retrying after 300ms');
    // small retry (some devices need a second call)
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      recordedXFile = await cameraController!.stopVideoRecording();
      _log('stopVideoRecording', 'retry stop returned XFile: ${recordedXFile?.path}');
    } catch (e2) {
      _log('stopVideoRecording', 'retry stop failed: $e2');
      Get.snackbar('Stop Recording Failed', 'Unable to stop recording: $e2', snackPosition: SnackPosition.BOTTOM);
      isRecording.value = false;
      isProcessing.value = false;
      recordingDuration.value = 0;
      return;
    }
  }

  isRecording.value = false;

  if (recordedXFile == null) {
    Get.snackbar('Recording Failed', 'No recorded file returned', snackPosition: SnackPosition.BOTTOM);
    isProcessing.value = false;
    recordingDuration.value = 0;
    return;
  }

  final tmpPath = recordedXFile.path;
  _log('stopVideoRecording', 'recorded tmpPath: $tmpPath');

  final tmpFile = File(tmpPath);

  // Aggressive polling + info logging
  const int maxAttempts = 20;
  const Duration attemptDelay = Duration(milliseconds: 500);
  bool ok = false;

  for (int attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      final exists = await tmpFile.exists();
      final len = exists ? await tmpFile.length() : -1;
      _log('stopVideoRecording', 'poll attempt $attempt: exists=$exists length=$len');

      // Consider valid if length > 1KB and path doesn't end with .temp
      if (exists && len > 1024 && !tmpPath.toLowerCase().endsWith('.temp')) {
        ok = true;
        break;
      }
    } catch (e) {
      _log('stopVideoRecording', 'poll error on attempt $attempt: $e');
    }
    await Future.delayed(attemptDelay);
  }

  // Final grace wait if still not ok
  if (!ok) {
    _log('stopVideoRecording', 'final grace delay 1000ms then re-check');
    await Future.delayed(const Duration(milliseconds: 1000));
    try {
      final exists = await tmpFile.exists();
      final len = exists ? await tmpFile.length() : -1;
      _log('stopVideoRecording', 'grace re-check: exists=$exists length=$len');
      if (exists && len > 1024 && !tmpPath.toLowerCase().endsWith('.temp')) {
        ok = true;
      }
    } catch (e) {
      _log('stopVideoRecording', 'grace re-check error: $e');
    }
  }

  if (!ok) {
    // LAST-RESORT: try copying with XFile.saveTo to a new destination and check the copy
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final destName = 'silence_video_fallback_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final destPath = p.join(appDir.path, destName);
      _log('stopVideoRecording', 'attempting fallback saveTo -> $destPath');

      await recordedXFile.saveTo(destPath);
      final fallbackFile = File(destPath);
      if (await fallbackFile.exists() && (await fallbackFile.length()) > 1024) {
        _log('stopVideoRecording', 'fallback saveTo succeeded: ${fallbackFile.path} len=${await fallbackFile.length()}');
        // proceed using fallbackFile
        final videoController = Get.put(ReviewVideoAndShareController());
        await videoController.setCapturedVideo(fallbackFile);
        // try gallery save (non-fatal)
        try {
          final perm = await _requestGalleryPermission();
          if (perm.isGranted) {
            await ImageGallerySaverPlus.saveFile(fallbackFile.path, name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}');
          }
        } catch (e) {
          _log('stopVideoRecording', 'gallery save (fallback) failed: $e');
        }
        Get.to(() => const ReviewVideoAndShareScreen(), arguments: fallbackFile.path);
        isProcessing.value = false;
        recordingDuration.value = 0;
        _recordingStartedFromPress = false;
        return;
      } else {
        _log('stopVideoRecording', 'fallback saveTo produced invalid file or too small');
      }
    } catch (e) {
      _log('stopVideoRecording', 'fallback saveTo exception: $e');
    }

    // Still not ok -> notify user with logs
    Get.snackbar(
      'Video Error',
      'Invalid or incomplete video file. Please try recording again. (check logs for "APP_CAMERA")',
      snackPosition: SnackPosition.BOTTOM,
    );
    isProcessing.value = false;
    recordingDuration.value = 0;
    _recordingStartedFromPress = false;
    return;
  }

  // At this point tmpFile exists and looks valid, copy to stable app folder using XFile.saveTo if possible
  File finalFile;
  try {
    final appDir = await getApplicationDocumentsDirectory();
    final filename = 'silence_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final destPath = p.join(appDir.path, filename);
    _log('stopVideoRecording', 'copying recorded tmp -> $destPath');

    // Prefer XFile.saveTo because some platforms require plugin-level copy
    try {
      await recordedXFile.saveTo(destPath);
      finalFile = File(destPath);
    } catch (e) {
      _log('stopVideoRecording', 'recordedXFile.saveTo failed: $e, falling back to File.copy');
      finalFile = await tmpFile.copy(destPath);
    }

    final finalLen = await finalFile.length();
    _log('stopVideoRecording', 'final file created: ${finalFile.path} len=$finalLen');

    if (finalLen <= 1024) {
      _log('stopVideoRecording', 'final file too small after copy -> aborting');
      Get.snackbar('Video Error', 'Recorded file too small after copy', snackPosition: SnackPosition.BOTTOM);
      isProcessing.value = false;
      recordingDuration.value = 0;
      return;
    }
  } catch (e) {
    _log('stopVideoRecording', 'error copying to final location: $e');
    Get.snackbar('File Error', 'Failed to copy recorded video: $e', snackPosition: SnackPosition.BOTTOM);
    isProcessing.value = false;
    recordingDuration.value = 0;
    return;
  }

  // Try to save to gallery (best-effort, non-blocking)
  try {
    final perm = await _requestGalleryPermission();
    if (perm.isGranted) {
      try {
        await ImageGallerySaverPlus.saveFile(
          finalFile.path,
          name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
        );
        _log('stopVideoRecording', 'saved to gallery (attempted)');
      } catch (e) {
        _log('stopVideoRecording', 'save to gallery failed: $e');
      }
    } else {
      _log('stopVideoRecording', 'gallery permission not granted; skipping save');
    }
  } catch (e) {
    _log('stopVideoRecording', 'gallery permission flow error: $e');
  }

  // Finally: set controller and navigate to review screen
  try {
    final reviewVideoController = Get.put(ReviewVideoAndShareController());
    await reviewVideoController.setCapturedVideo(finalFile);
    Get.to(() => const ReviewVideoAndShareScreen(), arguments: finalFile.path);
  } catch (e) {
    _log('stopVideoRecording', 'navigation or video init failed: $e');
    Get.snackbar('Navigation Error', 'Failed to open review screen: $e', snackPosition: SnackPosition.BOTTOM);
  } finally {
    isProcessing.value = false;
    recordingDuration.value = 0;
    _recordingStartedFromPress = false;
  }
}


  Future<PermissionStatus> _requestGalleryPermission() async {
    if (Platform.isIOS) {
      return await Permission.photos.request();
    } else if (Platform.isAndroid) {
      // On recent Android versions, Storage permission handling differs, but requesting photos/storage is fine
      final status = await Permission.storage.request();
      if (status.isGranted) return status;

      // try Manage External Storage for Android 11+ (only if necessary)
      if (await Permission.manageExternalStorage.isDenied) {
        final status2 = await Permission.manageExternalStorage.request();
        return status2;
      }
      return status;
    } else {
      return Permission.photos.request();
    }
  }

  // Press handlers used by UI
  void handlePressStart() {
    if (isRecording.value || isProcessing.value) return;
    _pressTimer?.cancel();
    _pressTimer = Timer(longPressThreshold, () async {
      await startVideoRecording();
    });
  }

  void handlePressEnd() {
    // Quick tap -> take photo
    if (_pressTimer != null && _pressTimer!.isActive) {
      _pressTimer!.cancel();
      _pressTimer = null;
      capturePhoto();
      return;
    }

    // If we started recording via press, stop
    if (isRecording.value && _recordingStartedFromPress) {
      stopVideoRecording();
    } else {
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
        await videoController.setCapturedVideo(file);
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
