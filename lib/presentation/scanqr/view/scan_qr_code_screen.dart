import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:get/get.dart';

class ScanQrScreen extends StatelessWidget {
  const ScanQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The SingleChildScrollView is the key to preventing overflow.
    // It allows the content to be scrolled if it exceeds the available screen height.
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with curve bottom
            ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30.r),
                bottomRight: Radius.circular(30.r),
              ),
              child: Container(
                width: double.infinity,
                color: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Back icon
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                      ),
                      // Title
                      Padding(
                        padding: EdgeInsets.only(left: 3.w),
                        child: HeadingText(
                          "Scan QR Code",
                          color: Colors.white,
                          fontSize: 28.sp,
                          isBold: true,
                        ),
                      ),
                      // Image icon button
                      Spacer(), // Pushes the icon to the end
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          'assets/icons/gallery_icon.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                          height: 23.sp,
                          width: 23.sp,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 25.h),

            // SVG icon under header
            SvgPicture.asset(
              "assets/icons/qr_scan.svg",
              height: 90.h,
              width: 90.w,
            ),

            SizedBox(height: 2.h),

            // Texts
            HeadingText(
              "Position QR code in frame",
              color: AppColors.textDark,
              fontSize: 18.sp,
              isBold: true,
            ),
            SizedBox(height: 6.h),
            BodyText(
              "Hold your device steady and align the QR code",
              color: AppColors.textSecondary,
              fontSize: 14.sp,
            ),

            SizedBox(height: 20.h),

            Container(
              height: 280.h,
              width: 310.w,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 2.w),
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(
                      0x26B297E3,
                    ).withOpacity(0.12), // rgba(178, 151, 227, 0.15)
                    const Color(
                      0x26B297E3,
                    ).withOpacity(0.12), // rgba(178, 151, 227, 0.15)
                  ],
                ),
              ),
              child: Image.asset(
                "assets/images/sample_qr.png",
                height: 270.h,
                width: 280.w,
                fit: BoxFit.contain,
              ),
            ),

            SizedBox(height: 30.h),

            // Bottom row with camera & scan icons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Camera icon button
                CircleAvatar(
                  radius: 28.r,
                  backgroundColor: AppColors.primary,
                  child: SvgPicture.asset(
                    "assets/icons/rotate_camera.svg",
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                    height: 28.h,
                    width: 28.w,
                  ),
                ),
                SizedBox(width: 20.w),
                // Scan icon button
                Container(
                  padding: EdgeInsets.all(2.3.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.16),
                      width: 2.3.w,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 25.r,
                    backgroundColor: Colors.white,
                    child: SvgPicture.asset(
                      'assets/icons/scan_button.svg',
                      colorFilter: ColorFilter.mode(
                        AppColors.primary,
                        BlendMode.srcIn,
                      ),
                      height: 20.h,
                      width: 20.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
