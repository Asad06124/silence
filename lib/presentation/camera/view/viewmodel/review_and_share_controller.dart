import 'dart:io';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/core/services/status_service.dart';


class ReviewAndShareController extends GetxController {
  final Rx<File?> capturedImage = Rx<File?>(null);
  final StatusService _statusService = StatusService();

  void setCapturedImage(File file) {
    capturedImage.value = file;
  }

  void retakePhoto() {
    Get.back();
  }

  Future<void> confirmPhoto() async {
    try {
      final image = capturedImage.value;
      if (image == null) {
        Get.snackbar('Error', 'No image found to save');
        return;
      }

      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        Get.snackbar('Permission Denied', 'Gallery permission is required.');
        return;
      }

      final Uint8List bytes = await image.readAsBytes();
      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 100,
        name: 'silence_photo_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess'] == true) {
        // ✅ Upload to Firebase as status
        await _statusService.uploadStatus(image, 'image');
        Get.snackbar('Success', 'Photo saved and uploaded as status!');
      } else {
        Get.snackbar('Error', 'Failed to save photo.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e');
    }
  }
}
