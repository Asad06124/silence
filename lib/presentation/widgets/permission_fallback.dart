import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart' as easy;

class PermissionFallback extends StatelessWidget {
  final String permissionName; // e.g. "Contacts", "Location"
  final VoidCallback? onRetry;

  const PermissionFallback({
    super.key,
    required this.permissionName,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 48.sp, color: Colors.grey),
            SizedBox(height: 16.h),
            Text(
              easy.tr('permission_denied_title', args: [permissionName]),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              easy.tr('permission_denied_message'),
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => openAppSettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                easy.tr('open_settings'),
                style: TextStyle(fontSize: 14.sp, color: Colors.white),
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              TextButton(
                onPressed: onRetry,
                child: Text(
                  easy.tr('retry_permission'),
                  style: TextStyle(fontSize: 14.sp, color: Colors.blue),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
