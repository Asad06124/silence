import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:flutter/material.dart';
import 'package:get/Get.dart';
import 'package:image/image.dart' as img; // Add 'image: ^4.1.4' to pubspec.yaml
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/review_video_and_share_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';

class AppCameraController extends GetxController with WidgetsBindingObserver {
  // Config
  static const Duration longPressThreshold = Duration(milliseconds: 200);
  static const int fileFinalizeRetries = 8;
  static const Duration fileFinalizeRetryDelay = Duration(milliseconds: 300);
  static const int minFileSizeBytes = 1024;
  static const int maxInitRetries = 5;

  static const Duration initRetryDelay = Duration(milliseconds: 1000);
  final isProcessing = false.obs;
  final isCameraInitialized = false.obs;
  final isRecording = false.obs;
  final recordingDuration = 0.obs;
  final initializationFailed = false.obs;
  final hasCameraPermissions = false.obs;
  final isCameraPermissionPermanentlyDenied = false.obs;
  final isMicrophonePermissionPermanentlyDenied = false.obs;

  CameraController? cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;
  Timer? _timer;
  Timer? _pressTimer;
  bool _recordingStartedFromPress = false;

  Future<void> capturePhoto() async {
    if (isProcessing.value ||
        !(cameraController?.value.isInitialized ?? false) ||
        isRecording.value) {
      developer.log(
        'Capture photo skipped: processing=$isProcessing, initialized=${cameraController?.value.isInitialized}, recording=$isRecording',
        name: 'AppCameraController',
      );
      return;
    }
    isProcessing.value = true;
    try {
      final XFile image = await cameraController!.takePicture();
      final correctedImage = await _flipImage(image); // Flip for front camera
      final reviewController = Get.put(ReviewAndShareController());
      reviewController.setCapturedImage(File(correctedImage.path));
      Get.to(
        () => const ReviewAndShareScreen(),
        arguments: correctedImage.path,
      );
      developer.log(
        'Photo captured and corrected: ${correctedImage.path}',
        name: 'AppCameraController',
      );
      await _initCameraWithRetry();
    } catch (e, stackTrace) {
      developer.log(
        'Capture photo failed: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Capture Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    developer.log(
      'AppLifecycleState changed: $state',
      name: 'AppCameraController',
    );
    if (cameraController == null && state != AppLifecycleState.resumed) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _safeDisposeController();
    } else if (state == AppLifecycleState.resumed) {
      if (!hasCameraPermissions.value) {
        developer.log(
          'Resuming: Skipping camera initialization because permissions are not granted',
          name: 'AppCameraController',
        );
        return;
      }

      if (!isCameraInitialized.value && !isProcessing.value) {
        developer.log(
          'Resuming: Triggering camera reinitialization',
          name: 'AppCameraController',
        );
        _initCameraWithRetry();
      }
    }
  }

  void handlePressEnd() {
    if (_pressTimer != null && _pressTimer!.isActive) {
      _pressTimer!.cancel();
      _pressTimer = null;
      capturePhoto();
      return;
    }
    if (isRecording.value && _recordingStartedFromPress) {
      stopVideoRecording();
    } else {
      _pressTimer?.cancel();
      _pressTimer = null;
    }
  }

  void handlePressStart() {
    if (isRecording.value || isProcessing.value) {
      developer.log(
        'Handle press start skipped: recording=$isRecording, processing=$isProcessing',
        name: 'AppCameraController',
      );
      return;
    }
    _pressTimer?.cancel();
    _pressTimer = Timer(longPressThreshold, () async {
      await startVideoRecording();
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _safeDisposeController();
    super.onClose();
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    final permissionsGranted = await requestCameraPermissions();
    if (permissionsGranted) {
      try {
        cameras = await availableCameras(); // preload early
      } catch (e, stackTrace) {
        developer.log(
          'Preloading cameras failed: $e',
          name: 'AppCameraController',
          stackTrace: stackTrace,
        );
      }
      await _initCameraWithRetry();
    } else {
      initializationFailed.value = true;
    }

    await _requestGalleryPermission();
  }

  void onResumed() {
    if (!hasCameraPermissions.value) {
      developer.log(
        'onResumed: Permissions missing, skipping camera reinitialization',
        name: 'AppCameraController',
      );
      return;
    }

    if (!isCameraInitialized.value && !isProcessing.value) {
      developer.log(
        'onResumed: Triggering camera reinitialization',
        name: 'AppCameraController',
      );
      _initCameraWithRetry();
    }
  }

  Future<void> openCameraPermissionSettings() async {
    await openAppSettings();
  }

  Future<void> pickFromGallery() async {
    if (isProcessing.value) {
      developer.log(
        'Pick from gallery skipped: already processing',
        name: 'AppCameraController',
      );
      return;
    }

    isProcessing.value = true;
    try {
      var galleryPermission = await _requestGalleryPermission();

      if (!galleryPermission.isGranted) {
        developer.log(
          'Gallery permission not granted, requesting...',
          name: 'AppCameraController',
        );
        galleryPermission = await _requestGalleryPermission();
      }

      if (!galleryPermission.isGranted) {
        developer.log(
          'Gallery permission denied by user',
          name: 'AppCameraController',
        );
        Get.snackbar(
          easy.tr('permission_needed'),
          easy.tr('gallery_permission_needed'),
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );

        isProcessing.value = false;
        return;
      }

      // Localized bottom sheet
      final choice = await showModalBottomSheet<String>(
        context: Get.context!,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo, color: Colors.blue),
                title: Text(easy.tr('pick_photo')),
                onTap: () => Navigator.pop(context, 'photo'),
              ),
              ListTile(
                leading: const Icon(Icons.videocam, color: Colors.deepPurple),
                title: Text(easy.tr('pick_video')),
                onTap: () => Navigator.pop(context, 'video'),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.close, color: Colors.red),
                title: Text(easy.tr('cancel')),
                onTap: () => Navigator.pop(context, null),
              ),
            ],
          ),
        ),
      );

      if (choice == null) {
        developer.log(
          'User canceled gallery choice',
          name: 'AppCameraController',
        );
        isProcessing.value = false;
        return;
      }

      final picker = ImagePicker();
      XFile? file;

      try {
        if (choice == 'photo') {
          file = await picker.pickImage(source: ImageSource.gallery);
        } else if (choice == 'video') {
          file = await picker.pickVideo(
            source: ImageSource.gallery,
            maxDuration: const Duration(minutes: 5),
          );
        }
      } catch (e) {
        developer.log('ImagePicker error: $e', name: 'AppCameraController');
        Get.snackbar(
          easy.tr('error'),
          easy.tr('gallery_error'),
          snackPosition: SnackPosition.BOTTOM,
        );

        isProcessing.value = false;
        return;
      }

      if (file == null) {
        developer.log(
          'No file selected from gallery',
          name: 'AppCameraController',
        );
        isProcessing.value = false;
        return;
      }

      final selectedFile = File(file.path);
      final isVideo = choice == 'video';
      developer.log(
        'Gallery file selected: ${file.path}, isVideo: $isVideo',
        name: 'AppCameraController',
      );

      if (isVideo) {
        final videoController = Get.put(ReviewVideoAndShareController());
        await videoController.setCapturedVideo(selectedFile);
        Get.to(
          () => const ReviewVideoAndShareScreen(),
          arguments: selectedFile.path,
        );
      } else {
        final reviewController = Get.put(ReviewAndShareController());
        reviewController.setCapturedImage(selectedFile);
        Get.to(
          () => const ReviewAndShareScreen(),
          arguments: selectedFile.path,
        );
      }
    } catch (e, stackTrace) {
      developer.log(
        'Gallery picker error: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      Get.snackbar(
        easy.tr('error'),
        easy.tr('failed_to_open_gallery'),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
      if (!isCameraInitialized.value && !isProcessing.value) {
        developer.log(
          'Reinitializing camera after gallery pick',
          name: 'AppCameraController',
        );
        await _initCameraWithRetry();
      }
    }
  }

  Future<bool> requestCameraPermissions() async {
    developer.log(
      'requestCameraPermissions called',
      name: 'AppCameraController',
    );

    final currentCameraStatus = await Permission.camera.status;
    developer.log(
      'Current camera status before request: $currentCameraStatus',
      name: 'AppCameraController',
    );

    // If already granted, return immediately
    if (currentCameraStatus.isGranted) {
      developer.log(
        'Camera permission already granted, skipping request',
        name: 'AppCameraController',
      );
      hasCameraPermissions.value = true;
      isCameraPermissionPermanentlyDenied.value = false;
      return true;
    }

    // Request permission via the dedicated method
    final granted = await _requestCameraPermission();
    developer.log(
      'Camera permission request result: $granted, hasCameraPermissions: ${hasCameraPermissions.value}',
      name: 'AppCameraController',
    );
    return granted;
  }

  Future<bool> requestMicrophonePermission() async {
    final currentMicStatus = await Permission.microphone.status;
    if (currentMicStatus.isGranted) {
      isMicrophonePermissionPermanentlyDenied.value = false;
      return true;
    }

    final micPermission = await Permission.microphone.request();
    isMicrophonePermissionPermanentlyDenied.value =
        micPermission.isPermanentlyDenied;

    if (!micPermission.isGranted) {
      Get.snackbar(
        'Microphone Permission',
        micPermission.isPermanentlyDenied
            ? 'Microphone permission is permanently denied. Please enable it from Settings to record video with sound.'
            : 'Microphone permission is required to record video with sound.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    }

    return micPermission.isGranted;
  }

  // Public method to trigger retry
  Future<void> retryCameraInitialization() async {
    developer.log(
      'retryCameraInitialization called',
      name: 'AppCameraController',
    );
    await _initCameraWithRetry();
  }

  Future<void> startVideoRecording() async {
    if (isProcessing.value ||
        !(cameraController?.value.isInitialized ?? false) ||
        isRecording.value) {
      developer.log(
        'Start video recording skipped: processing=$isProcessing, initialized=${cameraController?.value.isInitialized}, recording=$isRecording',
        name: 'AppCameraController',
      );
      return;
    }

    final micGranted = await requestMicrophonePermission();
    if (!micGranted) {
      developer.log(
        'Video recording cancelled because microphone permission was not granted',
        name: 'AppCameraController',
      );
      return;
    }

    isProcessing.value = true;
    try {
      await cameraController!.startVideoRecording();
      isRecording.value = true;
      recordingDuration.value = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordingDuration.value++;
      });
      _recordingStartedFromPress = true;
      developer.log('Started video recording', name: 'AppCameraController');
    } catch (e, stackTrace) {
      isRecording.value = false;
      _timer?.cancel();
      developer.log(
        'Start video recording failed: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Recording Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> stopVideoRecording() async {
    if (!isRecording.value) {
      developer.log(
        'Stop video recording skipped: not recording',
        name: 'AppCameraController',
      );
      return;
    }
    isProcessing.value = true;
    _timer?.cancel();

    XFile? recordedXFile;
    try {
      developer.log('Stopping video recording', name: 'AppCameraController');
      recordedXFile = await cameraController!.stopVideoRecording();
      developer.log(
        'Video recording stopped: ${recordedXFile.path}',
        name: 'AppCameraController',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Stop video recording failed, retrying: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      await Future.delayed(const Duration(milliseconds: 300));
      try {
        recordedXFile = await cameraController!.stopVideoRecording();
        developer.log(
          'Retry stop video recording succeeded: ${recordedXFile.path}',
          name: 'AppCameraController',
        );
      } catch (e2, stackTrace2) {
        developer.log(
          'Retry stop video recording failed: $e2',
          name: 'AppCameraController',
          stackTrace: stackTrace2,
        );
        Get.snackbar(
          'Stop Recording Failed',
          'Unable to stop recording: $e2',
          snackPosition: SnackPosition.BOTTOM,
        );
        isRecording.value = false;
        isProcessing.value = false;
        recordingDuration.value = 0;
        return;
      }
    }

    isRecording.value = false;
    final tmpPath = recordedXFile.path;
    final tmpFile = File(tmpPath);

    bool ok = false;
    const int maxAttempts = 20;
    const Duration attemptDelay = Duration(milliseconds: 500);

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final exists = await tmpFile.exists();
        final len = exists ? await tmpFile.length() : -1;
        developer.log(
          'Poll attempt $attempt: exists=$exists, length=$len',
          name: 'AppCameraController',
        );
        if (exists &&
            len > minFileSizeBytes &&
            !tmpPath.toLowerCase().endsWith('.temp')) {
          ok = true;
          break;
        }
      } catch (e) {
        developer.log(
          'Poll error on attempt $attempt: $e',
          name: 'AppCameraController',
        );
      }
      await Future.delayed(attemptDelay);
    }

    if (!ok) {
      developer.log(
        'Final grace delay for file check',
        name: 'AppCameraController',
      );
      await Future.delayed(const Duration(milliseconds: 1000));
      try {
        final exists = await tmpFile.exists();
        final len = exists ? await tmpFile.length() : -1;
        developer.log(
          'Grace re-check: exists=$exists, length=$len',
          name: 'AppCameraController',
        );
        if (exists &&
            len > minFileSizeBytes &&
            !tmpPath.toLowerCase().endsWith('.temp')) {
          ok = true;
        }
      } catch (e) {
        developer.log('Grace re-check error: $e', name: 'AppCameraController');
      }
    }

    if (!ok) {
      try {
        final appDir = await getApplicationDocumentsDirectory();
        final destName =
            'silence_video_fallback_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final destPath = p.join(appDir.path, destName);
        developer.log(
          'Attempting fallback saveTo: $destPath',
          name: 'AppCameraController',
        );
        await recordedXFile.saveTo(destPath);
        final fallbackFile = File(destPath);
        if (await fallbackFile.exists() &&
            (await fallbackFile.length()) > minFileSizeBytes) {
          developer.log(
            'Fallback saveTo succeeded: ${fallbackFile.path}',
            name: 'AppCameraController',
          );
          final videoController = Get.put(ReviewVideoAndShareController());
          await videoController.setCapturedVideo(fallbackFile);
          try {
            final perm = await _requestGalleryPermission();
            if (perm.isGranted) {
              await ImageGallerySaverPlus.saveFile(
                fallbackFile.path,
                name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
              );
              developer.log(
                'Saved fallback video to gallery',
                name: 'AppCameraController',
              );
            }
          } catch (e) {
            developer.log(
              'Gallery save (fallback) failed: $e',
              name: 'AppCameraController',
            );
          }
          Get.to(
            () => const ReviewVideoAndShareScreen(),
            arguments: fallbackFile.path,
          );
          await _initCameraWithRetry();
          isProcessing.value = false;
          recordingDuration.value = 0;
          _recordingStartedFromPress = false;
          return;
        }
      } catch (e) {
        developer.log(
          'Fallback saveTo failed: $e',
          name: 'AppCameraController',
        );
      }
      developer.log(
        'Video file invalid or incomplete',
        name: 'AppCameraController',
      );
      Get.snackbar(
        'Video Error',
        'Invalid or incomplete video file. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      isProcessing.value = false;
      recordingDuration.value = 0;
      _recordingStartedFromPress = false;
      return;
    }

    File finalFile;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final filename =
          'silence_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final destPath = p.join(appDir.path, filename);
      developer.log(
        'Copying recorded video to: $destPath',
        name: 'AppCameraController',
      );
      try {
        await recordedXFile.saveTo(destPath);
        finalFile = File(destPath);
      } catch (e) {
        developer.log(
          'XFile.saveTo failed: $e, falling back to File.copy',
          name: 'AppCameraController',
        );
        finalFile = await tmpFile.copy(destPath);
      }
      final finalLen = await finalFile.length();
      developer.log(
        'Final file created: ${finalFile.path}, length=$finalLen',
        name: 'AppCameraController',
      );
      if (finalLen <= minFileSizeBytes) {
        developer.log(
          'Final file too small: $finalLen bytes',
          name: 'AppCameraController',
        );
        Get.snackbar(
          'Video Error',
          'Recorded file too small',
          snackPosition: SnackPosition.BOTTOM,
        );
        isProcessing.value = false;
        recordingDuration.value = 0;
        return;
      }
    } catch (e) {
      developer.log(
        'Error copying to final location: $e',
        name: 'AppCameraController',
      );
      Get.snackbar(
        'File Error',
        'Failed to copy recorded video: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      isProcessing.value = false;
      recordingDuration.value = 0;
      return;
    }

    try {
      final perm = await _requestGalleryPermission();
      if (perm.isGranted) {
        await ImageGallerySaverPlus.saveFile(
          finalFile.path,
          name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
        );
        developer.log('Saved video to gallery', name: 'AppCameraController');
      } else {
        developer.log(
          'Gallery permission not granted',
          name: 'AppCameraController',
        );
      }
    } catch (e) {
      developer.log('Gallery save failed: $e', name: 'AppCameraController');
    }

    try {
      final reviewVideoController = Get.put(ReviewVideoAndShareController());
      await reviewVideoController.setCapturedVideo(finalFile);
      Get.to(
        () => const ReviewVideoAndShareScreen(),
        arguments: finalFile.path,
      );
      developer.log(
        'Navigated to ReviewVideoAndShareScreen',
        name: 'AppCameraController',
      );
      await _initCameraWithRetry();
    } catch (e, stackTrace) {
      developer.log(
        'Navigation or video init failed: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Navigation Error',
        'Failed to open review screen: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
      recordingDuration.value = 0;
      _recordingStartedFromPress = false;
    }
  }

  Future<void> switchCamera() async {
    if (isProcessing.value ||
        isRecording.value ||
        cameras == null ||
        cameras!.length < 2) {
      developer.log(
        'Switch camera skipped: processing=$isProcessing, recording=$isRecording, cameras=${cameras?.length}',
        name: 'AppCameraController',
      );
      return;
    }
    isProcessing.value = true;
    isCameraInitialized.value = false;

    try {
      await _safeDisposeController();
      selectedCameraIndex = (selectedCameraIndex + 1) % cameras!.length;
      developer.log(
        'Switching to camera index $selectedCameraIndex',
        name: 'AppCameraController',
      );
      isProcessing.value = false; // Reset before reinitialization
      await _initCameraWithRetry(
        retries: maxInitRetries + 2,
        delay: const Duration(milliseconds: 500),
      );
      if (!isCameraInitialized.value) {
        throw CameraException(
          'switch_failed',
          'Failed to initialize camera after switch',
        );
      }
    } catch (e, stackTrace) {
      developer.log(
        'Switch camera failed: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Switch Camera Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      isProcessing.value = false; // Reset on failure
      await _initCameraWithRetry(); // Fallback to reinitialize on failure
    } finally {
      isProcessing.value = false;
    }
  }

  Future<XFile> _flipImage(XFile image) async {
    final isFrontCamera =
        cameras?[selectedCameraIndex].lensDirection ==
        CameraLensDirection.front;
    if (!isFrontCamera) return image;

    final fileBytes = await File(image.path).readAsBytes();
    img.Image imgImage = img.decodeImage(fileBytes)!;
    imgImage = img.flipHorizontal(imgImage); // Flip horizontally
    final flippedBytes = img.encodeJpg(imgImage, quality: 100);
    final tempDir = await getTemporaryDirectory();
    final flippedPath = '${tempDir.path}/flipped_${p.basename(image.path)}';
    await File(flippedPath).writeAsBytes(flippedBytes);
    return XFile(flippedPath);
  }

  Future<void> _initCamera() async {
    if (isProcessing.value) {
      developer.log(
        'Camera initialization skipped: already processing',
        name: 'AppCameraController',
      );
      return;
    }
    isProcessing.value = true;

    try {
      developer.log(
        'Starting camera initialization',
        name: 'AppCameraController',
      );

      // Check and request camera permission
      final currentCameraStatus = await Permission.camera.status;
      developer.log(
        'Camera status: $currentCameraStatus (granted: ${currentCameraStatus.isGranted}, permanently denied: ${currentCameraStatus.isPermanentlyDenied})',
        name: 'AppCameraController',
      );

      PermissionStatus cameraPermission;
      if (currentCameraStatus.isGranted) {
        cameraPermission = currentCameraStatus;
      } else if (currentCameraStatus.isPermanentlyDenied) {
        developer.log(
          'Camera permission is permanently denied',
          name: 'AppCameraController',
        );
        isCameraPermissionPermanentlyDenied.value = true;
        throw CameraPermissionException(
          'Camera permission is permanently denied',
        );
      } else {
        developer.log(
          'Camera permission not granted, requesting...',
          name: 'AppCameraController',
        );
        cameraPermission = await Permission.camera.request();
        developer.log(
          'Camera permission response: $cameraPermission',
          name: 'AppCameraController',
        );
      }

      // Check and request microphone permission
      final currentMicStatus = await Permission.microphone.status;
      developer.log(
        'Microphone status: $currentMicStatus (granted: ${currentMicStatus.isGranted}, permanently denied: ${currentMicStatus.isPermanentlyDenied})',
        name: 'AppCameraController',
      );

      PermissionStatus micPermission;
      if (currentMicStatus.isGranted) {
        micPermission = currentMicStatus;
      } else if (currentMicStatus.isPermanentlyDenied) {
        developer.log(
          'Microphone permission is permanently denied',
          name: 'AppCameraController',
        );
        isMicrophonePermissionPermanentlyDenied.value = true;
        throw CameraPermissionException(
          'Microphone permission is permanently denied',
        );
      } else {
        developer.log(
          'Microphone permission not granted, requesting...',
          name: 'AppCameraController',
        );
        micPermission = await Permission.microphone.request();
        developer.log(
          'Microphone permission response: $micPermission',
          name: 'AppCameraController',
        );
      }

      developer.log(
        'Permissions - Camera: ${cameraPermission.isGranted}, Microphone: ${micPermission.isGranted}',
        name: 'AppCameraController',
      );

      if (!cameraPermission.isGranted || !micPermission.isGranted) {
        developer.log(
          'Permissions not granted: camera=${cameraPermission.isGranted}, mic=${micPermission.isGranted}',
          name: 'AppCameraController',
        );

        final isPermanentDeny =
            cameraPermission.isPermanentlyDenied ||
            micPermission.isPermanentlyDenied;
        final message = isPermanentDeny
            ? 'Camera and microphone permissions are permanently denied. Please open Settings and enable them.'
            : 'Camera and microphone permissions are required to use the camera.';

        Get.snackbar(
          'Permission Denied',
          message,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );

        isProcessing.value = false;
        throw CameraPermissionException(
          'Camera: ${cameraPermission.isGranted}, Mic: ${micPermission.isGranted}',
        );
      }

      // Permissions are granted, proceed with camera initialization
      developer.log(
        'Permissions granted, proceeding with camera initialization',
        name: 'AppCameraController',
      );
      hasCameraPermissions.value = true;
      isCameraPermissionPermanentlyDenied.value = false;
      isMicrophonePermissionPermanentlyDenied.value = false;

      // Fetch available cameras
      cameras ??= await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        developer.log('No cameras available', name: 'AppCameraController');
        Get.snackbar(
          'Camera Error',
          'No cameras found',
          snackPosition: SnackPosition.BOTTOM,
        );
        isProcessing.value = false;
        return;
      }

      // Dispose existing controller
      await _safeDisposeController();

      // Initialize new controller
      developer.log(
        'Creating CameraController for camera index $selectedCameraIndex',
        name: 'AppCameraController',
      );
      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.veryHigh,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      developer.log('Initializing camera', name: 'AppCameraController');
      await cameraController!.initialize().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw CameraException('timeout', 'Camera initialization timed out');
        },
      );
      isCameraInitialized.value = true;
      developer.log(
        'Camera initialized: ${cameraController!.value.isInitialized}',
        name: 'AppCameraController',
      );
    } catch (e, stackTrace) {
      isCameraInitialized.value = false;
      developer.log(
        'Camera initialization error: $e',
        name: 'AppCameraController',
        stackTrace: stackTrace,
      );
      rethrow;
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> _initCameraWithRetry({
    int retries = maxInitRetries,
    Duration delay = initRetryDelay,
  }) async {
    initializationFailed.value = false;
    for (int attempt = 1; attempt <= retries; attempt++) {
      developer.log(
        'Attempt $attempt of $retries to initialize camera',
        name: 'AppCameraController',
      );
      try {
        await _initCamera();
        if (isCameraInitialized.value) {
          developer.log(
            'Camera initialized successfully on attempt $attempt',
            name: 'AppCameraController',
          );
          initializationFailed.value = false;
          return;
        }
      } on CameraPermissionException catch (e, stackTrace) {
        developer.log(
          'Camera initialization stopped due to permission issue: $e',
          name: 'AppCameraController',
          stackTrace: stackTrace,
        );
        initializationFailed.value = true;
        isProcessing.value = false;
        return;
      } catch (e, stackTrace) {
        developer.log(
          'Camera initialization failed on attempt $attempt: $e',
          name: 'AppCameraController',
          stackTrace: stackTrace,
        );
      }
      if (attempt < retries) {
        await Future.delayed(delay);
      }
    }
    developer.log(
      'Camera initialization failed after $retries attempts',
      name: 'AppCameraController',
    );
    initializationFailed.value = true;
    Get.snackbar(
      'Camera Error',
      'Failed to initialize camera after $retries attempts. Tap to retry.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
      onTap: (_) => retryCameraInitialization(),
    );
  }

  Future<bool> _requestCameraPermission() async {
    developer.log(
      'Starting camera permission request',
      name: 'AppCameraController',
    );

    final currentCameraStatus = await Permission.camera.status;
    developer.log(
      'Current camera status: $currentCameraStatus, isGranted: ${currentCameraStatus.isGranted}, isDenied: ${currentCameraStatus.isDenied}, isPermanentlyDenied: ${currentCameraStatus.isPermanentlyDenied}',
      name: 'AppCameraController',
    );

    // If already granted, return immediately
    if (currentCameraStatus.isGranted) {
      developer.log(
        'Camera permission already granted',
        name: 'AppCameraController',
      );
      hasCameraPermissions.value = true;
      isCameraPermissionPermanentlyDenied.value = false;
      return true;
    }

    // Only mark as permanently denied if it actually is
    if (currentCameraStatus.isPermanentlyDenied) {
      developer.log(
        'Camera permission is permanently denied',
        name: 'AppCameraController',
      );
      isCameraPermissionPermanentlyDenied.value = true;
      hasCameraPermissions.value = false;

      Get.snackbar(
        'Permission Denied',
        'Camera permission is permanently denied. Please open Settings and enable it.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
      return false;
    }

    // Attempt to request permission
    developer.log('Requesting camera permission', name: 'AppCameraController');
    final cameraPermission = await Permission.camera.request();

    developer.log(
      'Camera permission result: $cameraPermission, isGranted: ${cameraPermission.isGranted}, isPermanentlyDenied: ${cameraPermission.isPermanentlyDenied}',
      name: 'AppCameraController',
    );

    isCameraPermissionPermanentlyDenied.value =
        cameraPermission.isPermanentlyDenied;

    if (!cameraPermission.isGranted) {
      final message = cameraPermission.isPermanentlyDenied
          ? 'Camera permission is permanently denied. Please open Settings and enable it.'
          : 'Camera permission is required to use the camera.';

      Get.snackbar(
        'Permission Denied',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );

      hasCameraPermissions.value = false;
      return false;
    }

    developer.log(
      'Camera permission granted successfully',
      name: 'AppCameraController',
    );
    hasCameraPermissions.value = true;
    isCameraPermissionPermanentlyDenied.value = false;
    return true;
  }

  Future<PermissionStatus> _requestGalleryPermission() async {
    if (Platform.isIOS) {
      final status = await Permission.photos.status;
      if (status.isDenied || status.isRestricted) {
        return await Permission.photos.request();
      }
      return status;
    } else if (Platform.isAndroid) {
      if (await Permission.photos.isGranted ||
          await Permission.videos.isGranted) {
        return PermissionStatus.granted;
      }

      final androidVersion =
          int.tryParse(
            (await File(
              '/proc/version',
            ).readAsString()).replaceAll(RegExp(r'[^0-9]'), ''),
          ) ??
          33;

      if (androidVersion >= 33) {
        final photosStatus = await Permission.photos.request();
        final videosStatus = await Permission.videos.request();
        if (photosStatus.isGranted || videosStatus.isGranted) {
          return PermissionStatus.granted;
        }
        return PermissionStatus.denied;
      } else {
        final storageStatus = await Permission.storage.status;
        if (storageStatus.isDenied) {
          final result = await Permission.storage.request();
          if (result.isGranted) return result;
        }

        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus;
      }
    } else {
      return PermissionStatus.denied;
    }
  }

  Future<void> _safeDisposeController() async {
    developer.log('Disposing camera controller', name: 'AppCameraController');
    _timer?.cancel();
    recordingDuration.value = 0;
    isRecording.value = false;
    _pressTimer?.cancel();
    _recordingStartedFromPress = false;

    if (cameraController != null) {
      try {
        if (cameraController!.value.isRecordingVideo) {
          await cameraController!.stopVideoRecording();
          developer.log(
            'Stopped video recording during dispose',
            name: 'AppCameraController',
          );
        }
      } catch (e) {
        developer.log(
          'Error stopping video recording during dispose: $e',
          name: 'AppCameraController',
        );
      }
      try {
        await cameraController!.dispose();
        developer.log(
          'Camera controller disposed',
          name: 'AppCameraController',
        );
      } catch (e) {
        developer.log(
          'Error disposing camera controller: $e',
          name: 'AppCameraController',
        );
      }
      cameraController = null;
    }
    isCameraInitialized.value = false;
  }
}

class CameraPermissionException implements Exception {
  final String message;

  CameraPermissionException([
    this.message = 'Camera or microphone permission denied',
  ]);

  @override
  String toString() => message;
}
