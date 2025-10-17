import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionManager extends GetxService {
  Future<void> requestAllRequiredPermissions({int maxRetries = 3}) async {
    final List<Permission> requiredPermissions = [
      Permission.camera,
      Permission.microphone,
      Permission.photos,
      Permission.storage,
      Permission.contacts,
      Permission.notification,
      Permission.location,
    ];

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      final denied = <Permission>[];

      for (final permission in requiredPermissions) {
        final status = await permission.request();
        if (!status.isGranted) denied.add(permission);
      }

      if (denied.isEmpty) {
        debugPrint('✅ All permissions granted on attempt $attempt');
        return;
      }

      if (attempt < maxRetries) {
        debugPrint('⚠️ Attempt $attempt: Some permissions denied. Retrying in 5 seconds...');
        await Future.delayed(const Duration(seconds: 5));
      } else {
        final permanentlyDenied = <Permission>[];

        for (final permission in denied) {
          if (await permission.isPermanentlyDenied) {
            permanentlyDenied.add(permission);
          }
        }

        if (permanentlyDenied.isNotEmpty) {
          Get.snackbar(
            'Permissions Required',
            'Some permissions were permanently denied. Please enable them in settings for full app experience.',
            snackPosition: SnackPosition.BOTTOM,
          );
          await openAppSettings();
        } else {
          debugPrint('❌ Final attempt: Some permissions still denied, but not permanently.');
        }
      }
    }
  }

  /// Open app settings manually if user permanently denies
  Future<void> openAppSettingsIfDenied() async {
    final permissions = [
      Permission.camera,
      Permission.storage,
      Permission.photos,
      Permission.contacts,
      Permission.notification,
      Permission.location,
    ];

    for (final permission in permissions) {
      if (await permission.isPermanentlyDenied) {
        await openAppSettings();
        break;
      }
    }
  }
}
