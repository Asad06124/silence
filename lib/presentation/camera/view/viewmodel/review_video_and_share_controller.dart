import 'dart:io';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:silence/core/services/status_service.dart';
import 'package:video_player/video_player.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class ReviewVideoAndShareController extends GetxController {
  final Rx<File?> capturedVideo = Rx<File?>(null);
  VideoPlayerController? videoPlayerController;
  final isVideoInitialized = false.obs;
  final StatusService _statusService = StatusService();

  void setCapturedVideo(File file) async {
    capturedVideo.value = file;
    await _initializeMedia(file);
  }

  Future<void> _initializeMedia(File file) async {
    if (!_isVideoFile(file.path)) {
      isVideoInitialized.value = false;
      return;
    }
    try {
      videoPlayerController = VideoPlayerController.file(file);
      await videoPlayerController!.initialize();
      videoPlayerController!.setLooping(true);
      videoPlayerController!.play();
      isVideoInitialized.value = true;
    } catch (e) {
      isVideoInitialized.value = false;
      Get.snackbar('Error', 'Failed to load video: $e');
    }
  }

  void retakeVideo() {
    _disposeVideoPlayer();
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

      final isVideo = _isVideoFile(file.path);

      if (isVideo) {
        final result = await ImageGallerySaverPlus.saveFile(
          file.path,
          name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (result['isSuccess'] == true) {
          await _statusService.uploadStatus(file, 'video');
          Get.snackbar('Success', 'Video saved & uploaded as status!');
        } else {
          Get.snackbar('Error', 'Failed to save video.');
        }
      } else {
        final Uint8List bytes = await file.readAsBytes();
        final result = await ImageGallerySaverPlus.saveImage(
          bytes,
          name: 'silence_image_${DateTime.now().millisecondsSinceEpoch}',
          quality: 100,
        );
        if (result['isSuccess'] == true) {
          await _statusService.uploadStatus(file, 'image');
          Get.snackbar('Success', 'Image saved & uploaded as status!');
        } else {
          Get.snackbar('Error', 'Failed to save image.');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save media: $e');
    } finally {
      _disposeVideoPlayer();
    }
  }

  void _disposeVideoPlayer() {
    videoPlayerController?.pause();
    videoPlayerController?.dispose();
    videoPlayerController = null;
    isVideoInitialized.value = false;
  }

  @override
  void onClose() {
    _disposeVideoPlayer();
    super.onClose();
  }

  bool _isVideoFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.avi') ||
        lower.endsWith('.mkv');
  }
}
