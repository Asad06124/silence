import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/scanqr/viewmodel/scan_qr_controller.dart';

class ScanQrScreen extends StatelessWidget {
  const ScanQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QrController());

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30.r),
                  bottomRight: Radius.circular(30.r),
                ),
                child: Container(
                  width: double.infinity,
                  color: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.arrow_back, color: Colors.white, size: 26.sp),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 3.w),
                        child: HeadingText(
                          "Scan QR Code",
                          color: Colors.white,
                          fontSize: 28.sp,
                          isBold: true,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: controller.scanFromGallery,
                        icon: SvgPicture.asset(
                          'assets/icons/gallery_icon.svg',
                          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                          height: 23.sp,
                          width: 23.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 25.h),

              SvgPicture.asset(
                "assets/icons/qr_scan.svg",
                height: 90.h,
                width: 90.w,
              ),

              SizedBox(height: 2.h),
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

              // ✅ Live camera feed box
              Container(
                height: 280.h,
                width: 310.w,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 2.w),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Obx(() {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        MobileScanner(
                          controller: controller.service.cameraController,
                          onDetect: (capture) {
                            final barcode = capture.barcodes.first;
                            if (barcode.rawValue != null) {
                              controller.onDetect(barcode.rawValue!);
                            }
                          },
                        ),
                        if (controller.scannedValue.isNotEmpty)
                          Container(
                            color: Colors.black54,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Scanned: ${controller.scannedValue.value}',
                                    style: const TextStyle(color: Colors.white, fontSize: 16),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: controller.resetScan,
                                    child: const Text('Scan Again'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ),
              ),

              SizedBox(height: 30.h),

              // Camera + Flash Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: controller.switchCamera,
                    child: CircleAvatar(
                      radius: 28.r,
                      backgroundColor: AppColors.primary,
                      child: SvgPicture.asset(
                        "assets/icons/rotate_camera.svg",
                        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                        height: 28.h,
                        width: 28.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 20.w),
                  GestureDetector(
                    onTap: controller.toggleFlash,
                    child: Container(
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
                          colorFilter: ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                          height: 20.h,
                          width: 20.w,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
