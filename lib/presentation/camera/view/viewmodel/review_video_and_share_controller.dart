import 'dart:io';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:silence/core/services/status_service.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';

class ReviewVideoAndShareController extends GetxController {
  final logger = Logger();
  final Rx<File?> capturedVideo = Rx<File?>(null);
  VideoPlayerController? videoPlayerController;
  final isVideoInitialized = false.obs;
  final StatusService _statusService = StatusService();

  Future<void> setCapturedVideo(File file) async {
    capturedVideo.value = file;
    logger.i("Received video file: ${file.path}");
    await _initializeMedia(file);
  }

  Future<void> _initializeMedia(File file) async {
    final path = file.path;
    if (!_isVideoFile(path)) {
      logger.w("Invalid video file: $path");
      isVideoInitialized.value = false;
      return;
    }

    await _disposeVideoPlayer();

    try {
      videoPlayerController = VideoPlayerController.file(file);
      await videoPlayerController!.initialize();
      videoPlayerController!.setLooping(true);
      await videoPlayerController!.play();
      isVideoInitialized.value = true;
      logger.i("Video initialized and playing successfully.");
    } catch (e) {
      logger.e("Video initialization failed: $e");
      isVideoInitialized.value = false;
      Get.snackbar('Error', 'Failed to load video: $e');
    }
  }

  Future<void> _disposeVideoPlayer() async {
    try {
      await videoPlayerController?.pause();
      await videoPlayerController?.dispose();
    } catch (e) {
      logger.w("Dispose error: $e");
    }
    videoPlayerController = null;
    isVideoInitialized.value = false;
  }

  void retakeVideo() {
    logger.i("Retaking video...");
    _disposeVideoPlayer();
    capturedVideo.value = null;
    Get.back();
  }

  Future<void> confirmMedia() async {
    final file = capturedVideo.value;
    if (file == null) {
      Get.snackbar('Error', 'No media found to save');
      return;
    }

    try {
      final permission = await Permission.photos.request();
      if (!permission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery permission required');
        return;
      }

      final result = await ImageGallerySaverPlus.saveFile(
        file.path,
        name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (result['isSuccess'] == true) {
        await _statusService.uploadStatus(file, 'video');
        Get.snackbar('Success', 'Video saved & uploaded as status!');
        logger.i("Video successfully saved and uploaded.");
      } else {
        Get.snackbar('Error', 'Failed to save video.');
      }
    } catch (e) {
      logger.e("Save media failed: $e");
      Get.snackbar('Error', 'Failed to save media: $e');
    } finally {
      await _disposeVideoPlayer();
    }
  }

  bool _isVideoFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.avi') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm');
  }

  @override
  void onClose() {
    _disposeVideoPlayer();
    super.onClose();
  }
}
