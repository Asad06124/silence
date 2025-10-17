import 'dart:io';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:video_player/video_player.dart';
import 'package:silence/core/services/status_service.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';
import 'package:video_compress/video_compress.dart';
import 'package:flutter/material.dart';

class ReviewVideoAndShareController extends GetxController {
  final logger = Logger();

  final Rx<File?> capturedVideo = Rx<File?>(null);
  VideoPlayerController? videoPlayerController;
  final isVideoInitialized = false.obs;
  final isPlaying = false.obs;
  final isUploading = false.obs;

  final position = Duration.zero.obs;
  final duration = Duration.zero.obs;

  final StatusService _statusService = StatusService();
  VoidCallback? _videoPlayerListener;

  Future<void> setCapturedVideo(File file) async {
    capturedVideo.value = file;
    await _initializeMedia(file);
  }

  Future<void> _initializeMedia(File file) async {
    await _disposeVideoPlayer();
    try {
      videoPlayerController = VideoPlayerController.file(file);
      await videoPlayerController!.initialize();
      duration.value = videoPlayerController!.value.duration;
      videoPlayerController!.setLooping(true);
      await videoPlayerController!.play();

      _videoPlayerListener = () {
        if (videoPlayerController != null) {
          position.value = videoPlayerController!.value.position;
          isPlaying.value = videoPlayerController!.value.isPlaying;
        }
      };

      videoPlayerController!.addListener(_videoPlayerListener!);
      isPlaying.value = true;
      isVideoInitialized.value = true;
      logger.i("✅ Video initialized successfully.");
    } catch (e) {
      logger.e("❌ Video init failed: $e");
      _showSnackbar('Error', 'Failed to load video', Colors.redAccent);
    }
  }

  Future<void> seekTo(Duration position) async {
    await videoPlayerController?.seekTo(position);
  }

  Future<void> confirmMedia() async {
    final file = capturedVideo.value;
    if (file == null) {
      _showSnackbar('Error', 'No media found to upload', Colors.redAccent);
      return;
    }

    isUploading.value = true;

    try {
      final permission = await Permission.photos.request();
      if (!permission.isGranted) {
        _showSnackbar('Permission Denied', 'Gallery permission required', Colors.orange);
        isUploading.value = false;
        return;
      }

      _showSnackbar('Processing', 'Compressing video, please wait...', AppColors.primary);
      logger.i("🟡 Starting video compression...");

      final compressed = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        includeAudio: true,
        deleteOrigin: false,
      );

      final uploadFile = compressed?.file ?? file;
      if (!uploadFile.existsSync()) throw Exception("Upload file does not exist");

      await ImageGallerySaverPlus.saveFile(
        uploadFile.path,
        name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
      );

      _showSnackbar('Uploading', 'Uploading video to status...', Colors.blueAccent);
      logger.i("🟢 Uploading to status...");

      // ✅ Wrap upload call safely
      bool success = await _statusService.uploadStatus(uploadFile, 'video').then((_) => true).catchError((e) {
        logger.w("Non-critical upload error caught: $e");
        return false;
      });

      if (success) {
        _showSnackbar('Success', 'Status uploaded successfully!', Colors.green);
        await Future.delayed(const Duration(seconds: 1));
        Get.offAllNamed('/navigationbar');
      } else {
        _showSnackbar('Warning', 'Upload completed but response uncertain', Colors.orange);
      }
    } catch (e, st) {
      logger.e("⛔ Video upload failed: $e\n$st");
      _showSnackbar('Error', 'Failed to upload video', Colors.redAccent);
    } finally {
      isUploading.value = false;
      await _disposeVideoPlayer();
    }
  }

  void _showSnackbar(String title, String message, Color color) {
    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        title,
        message,
        backgroundColor: color.withOpacity(0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        icon: const Icon(Icons.info, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    }
  }

  void retakeVideo() {
    _disposeVideoPlayer();
    capturedVideo.value = null;
    Get.back();
  }

  Future<void> _disposeVideoPlayer() async {
    try {
      if (videoPlayerController != null && _videoPlayerListener != null) {
        videoPlayerController!.removeListener(_videoPlayerListener!);
        _videoPlayerListener = null;
      }
      await videoPlayerController?.pause();
      await videoPlayerController?.dispose();
    } catch (e) {
      logger.w("Error disposing video player: $e");
    }
    videoPlayerController = null;
    isVideoInitialized.value = false;
    isPlaying.value = false;
  }

  @override
  void onClose() {
    _disposeVideoPlayer();
    super.onClose();
  }
}
