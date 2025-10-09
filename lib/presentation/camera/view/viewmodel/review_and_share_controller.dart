import 'dart:io';
import 'package:get/get.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class ReviewAndShareController extends GetxController {
  final Rx<File?> capturedImage = Rx<File?>(null);

  /// Set image file from camera
  void setCapturedImage(File file) {
    capturedImage.value = file;
  }

  /// Retake photo
  void retakePhoto() {
    Get.back(); // Go back to camera screen
  }

  /// Confirm photo (save/share placeholder)
  Future<void> confirmPhoto() async {
    try {
      final image = capturedImage.value;
      if (image == null) return;

      final bytes = await image.readAsBytes();
      await ImageGallerySaver.saveImage(bytes);

      Get.snackbar('Success', 'Photo saved successfully!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save image: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
