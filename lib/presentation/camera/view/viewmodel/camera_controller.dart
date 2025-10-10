import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/widgets.dart'; // Required for WidgetsBindingObserver
// Note: Ensure your import paths for views/controllers are correct
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/review_video_and_share_screen.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';


// CRITICAL FIX 1: Implement WidgetsBindingObserver to catch app state changes
class AppCameraController extends GetxController with WidgetsBindingObserver { 
  // === State Variables ===
  final isProcessing = false.obs; // Prevents race conditions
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
    // CRITICAL FIX 2: Add lifecycle observer
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  /// CRITICAL FIX 3: Handle App Lifecycle Events (User backgrounding the app)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If the controller isn't initialized, we can't do anything
    if (cameraController == null || !cameraController!.value.isInitialized) return;

    // Check if the app is going into the background (Inactive or Paused)
    if (state == AppLifecycleState.inactive || 
        state == AppLifecycleState.paused || 
        state == AppLifecycleState.detached) {
      
      print("App Lifecycle: Disposing camera due to state: $state.");
      _safeDisposeController();
    } 
    // If the app is coming back to the foreground (Resumed)
    else if (state == AppLifecycleState.resumed) {
      print("App Lifecycle: Re-initializing camera due to state: $state");
      if (!isCameraInitialized.value) {
        _initCamera();
      }
    }
  }

  /// Safely dispose the current controller's resources (Stops recording, disposes native resource)
  Future<void> _safeDisposeController() async {
    _timer?.cancel();
    isRecording.value = false;

    if (cameraController != null) {
      if (cameraController!.value.isRecordingVideo) {
         try { await cameraController!.stopVideoRecording(); } catch (_) {}
      }
      
      try {
        await cameraController!.dispose();
      } catch (e) {
        // Suppress benign native channel closure warnings
        print("WARNING: Error during CameraController dispose: $e");
      }
      cameraController = null;
    }
  }

  /// Initialize camera and request permissions
  Future<void> _initCamera() async {
    if (isProcessing.value) return; 
    isProcessing.value = true;
    try {
      final cameraPermission = await Permission.camera.request();
      final micPermission = await Permission.microphone.request();

      if (!cameraPermission.isGranted || !micPermission.isGranted) {
        Get.snackbar('Permission Denied', 'Camera and microphone permissions are required', 
          snackPosition: SnackPosition.BOTTOM);
        return;
      }

      cameras ??= await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        Get.snackbar('Camera Error', 'No camera found on device', 
          snackPosition: SnackPosition.BOTTOM);
        return;
      }
      
      await _safeDisposeController(); 

      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.medium, // Changed to medium for buffer stability
        enableAudio: true,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
      
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Error Initializing Camera', 'Please check app settings or restart the app.', 
        snackPosition: SnackPosition.BOTTOM);
      print('Camera Init Error: $e');
    } finally {
      isProcessing.value = false;
    }
  }

  /// Switch between front and back camera
  Future<void> switchCamera() async {
    if (isProcessing.value || isRecording.value) return; 
    if (cameras == null || cameras!.length < 2) {
      Get.snackbar('Info', 'Only one camera available', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isProcessing.value = true;
    isCameraInitialized.value = false;
    
    try {
      await _safeDisposeController();

      selectedCameraIndex = (selectedCameraIndex + 1) % cameras!.length;

      cameraController = CameraController(
        cameras![selectedCameraIndex],
        ResolutionPreset.medium,
        enableAudio: true,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true; 
      
    } catch (e) {
      isCameraInitialized.value = false;
      Get.snackbar('Error', 'Failed to switch camera.', snackPosition: SnackPosition.BOTTOM);
      print('Switch Camera Error: $e');
    } finally {
      isProcessing.value = false;
    }
  }

  /// 📸 Capture photo on single tap
  Future<void> capturePhoto() async {
    if (isProcessing.value || !(cameraController?.value.isInitialized ?? false)) return;
    if (isRecording.value) return; 
    
    isProcessing.value = true;
    try {
      final XFile image = await cameraController!.takePicture();

      final reviewController = Get.put(ReviewAndShareController());
      reviewController.setCapturedImage(File(image.path));

      Get.to(() => const ReviewAndShareScreen());
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture photo: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  /// 🎥 Start recording on long press hold
  Future<void> startVideoRecording() async {
    if (isProcessing.value || !(cameraController?.value.isInitialized ?? false)) return;
    if (isRecording.value) return;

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
      Get.snackbar('Error', 'Failed to start recording: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  /// 🛑 Stop recording on release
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
      Get.snackbar('Error', 'Failed to stop recording: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  /// 🖼 Pick image or video from gallery (shows both)
  Future<void> pickFromGallery() async {
    if (isProcessing.value) return;
    isProcessing.value = true;
    
    try {
      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery access is required', snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.media, allowMultiple: false,
      );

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
      Get.snackbar('Error', 'Failed to pick from gallery: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  /// Ensure disposal happens when the screen is popped AND the controller is removed by GetX
  @override
  void onClose() {
    // CRITICAL FIX 4: Remove the observer before disposing
    WidgetsBinding.instance.removeObserver(this);
    _safeDisposeController(); 
    super.onClose();
  }
}
