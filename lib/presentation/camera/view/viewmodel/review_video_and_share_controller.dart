import 'dart:io';
import 'package:get/get.dart';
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
      videoPlayerController!.setLooping(true);
      await videoPlayerController!.play();

      _videoPlayerListener = () {
        isPlaying.value = videoPlayerController?.value.isPlaying ?? false;
      };
      videoPlayerController!.addListener(_videoPlayerListener!);

      isPlaying.value = true;
      isVideoInitialized.value = true;
      logger.i("✅ Video initialized successfully.");
    } catch (e) {
      logger.e("❌ Video init failed: $e");
      Get.snackbar('Error', 'Failed to load video');
    }
  }

  Future<void> confirmMedia() async {
    final file = capturedVideo.value;
    if (file == null) {
      Get.snackbar('Error', 'No media found to upload');
      return;
    }

    isUploading.value = true;

    try {
      // 🔹 Request gallery permission
      final permission = await Permission.photos.request();
      if (!permission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery permission required');
        isUploading.value = false;
        return;
      }

      // 🔹 Notify user
      Get.snackbar('Processing', 'Compressing video, please wait...');
      logger.i("🟡 Starting video compression...");

      // 🔹 Compress video
      final compressed = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        includeAudio: true,
        deleteOrigin: false,
      );

      if (compressed == null || compressed.file == null) {
        logger.w("⚠️ Compression failed or returned null. Using original file.");
      }

      final uploadFile = compressed?.file ?? file;
      if (!uploadFile.existsSync()) {
        throw Exception("Upload file does not exist: ${uploadFile.path}");
      }

      logger.i("📦 Final file size: ${(uploadFile.lengthSync() / 1024 / 1024).toStringAsFixed(2)} MB");

      // 🔹 Save to gallery
      try {
        await ImageGallerySaverPlus.saveFile(
          uploadFile.path,
          name: 'silence_video_${DateTime.now().millisecondsSinceEpoch}',
        );
      } catch (e) {
        logger.w("⚠️ Could not save video to gallery: $e");
      }

      // 🔹 Upload to Firestore / backend
      Get.snackbar('Uploading', 'Uploading video to status...');
      await _statusService.uploadStatus(uploadFile, 'video');

      logger.i("✅ Video uploaded successfully.");
      Get.snackbar('Success', 'Status uploaded successfully!');

      // 🔹 Navigate user to inbox after short delay
      await Future.delayed(const Duration(seconds: 1));
      Get.offAllNamed('/inbox');
    } catch (e, st) {
      logger.e("⛔ Video upload failed: $e\n$st");
      Get.snackbar('Error', 'Failed to upload video');
    } finally {
      isUploading.value = false;
      await _disposeVideoPlayer();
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
