import 'dart:io';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class ReviewAndShareController extends GetxController {
  final Rx<File?> capturedImage = Rx<File?>(null);

  /// Set image file from camera
  void setCapturedImage(File file) {
    capturedImage.value = file;
  }

  /// Retake photo — go back to camera screen
  void retakePhoto() {
    Get.back();
  }

  /// Save photo to gallery using image_gallery_saver_plus
  Future<void> confirmPhoto() async {
    try {
      final image = capturedImage.value;
      if (image == null) {
        Get.snackbar('Error', 'No image found to save');
        return;
      }

      // Request permissions (camera + photos)
      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Gallery permission is required to save image.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Read bytes from the file
      final Uint8List bytes = await image.readAsBytes();

      // Save image to gallery
      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 100,
        name: 'silence_photo_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess'] == true) {
        Get.snackbar(
          'Success',
          'Photo saved to gallery successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to save photo.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
