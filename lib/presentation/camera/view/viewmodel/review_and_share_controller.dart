import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/core/services/status_service.dart';
import 'package:silence/core/theme/app_colors.dart';

class ReviewAndShareController extends GetxController {
  final Rx<File?> capturedImage = Rx<File?>(null);
  final StatusService _statusService = StatusService();
  final RxBool isUploading = false.obs;

  void setCapturedImage(File file) {
    capturedImage.value = file;
  }

  void retakePhoto() {
    Get.back();
  }

  Future<void> confirmPhoto() async {
    final image = capturedImage.value;
    if (image == null) {
      _showCustomSnackbar(
        title: "Error",
        message: "No image found to save",
        color: Colors.redAccent,
        icon: Icons.error_outline,
      );
      return;
    }

    try {
      isUploading.value = true;
      _showCustomSnackbar(
        title: "Uploading...",
        message: "Your status is being uploaded",
        color: AppColors.primary,
        icon: Icons.cloud_upload_outlined,
      );

      // Request permission
      final storagePermission = await Permission.photos.request();
      if (!storagePermission.isGranted) {
        _showCustomSnackbar(
          title: "Permission Denied",
          message: "Gallery permission is required.",
          color: Colors.orangeAccent,
          icon: Icons.warning_amber_rounded,
        );
        return;
      }

      // Save image
      final Uint8List bytes = await image.readAsBytes();
      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 100,
        name: 'silence_photo_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess'] == true) {
        // Upload to Firebase
        await _statusService.uploadStatus(image, 'image');

        _showCustomSnackbar(
          title: "Success",
          message: "Photo saved and uploaded successfully!",
          color: Colors.green,
          icon: Icons.check_circle_outline,
        );
      } else {
        _showCustomSnackbar(
          title: "Error",
          message: "Failed to save photo.",
          color: Colors.redAccent,
          icon: Icons.error_outline,
        );
      }
    } catch (e) {
      _showCustomSnackbar(
        title: "Error",
        message: "Something went wrong: $e",
        color: Colors.redAccent,
        icon: Icons.error_outline,
      );
    } finally {
      isUploading.value = false;
    }
  }

  // 🔹 Custom Snackbar Widget
  void _showCustomSnackbar({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();

    Get.snackbar(
      "",
      "",
      titleText: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
      messageText: Padding(
        padding: const EdgeInsets.only(left: 30),
        child: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
      backgroundColor: color.withOpacity(0.95),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 500),
      isDismissible: true,
      icon: null,
    );
  }
}
