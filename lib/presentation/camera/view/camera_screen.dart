import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ Needed for AnnotatedRegion
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // ✅ Transparent status bar
        statusBarIconBrightness: Brightness.light, // ✅ White icons (Android)
        statusBarBrightness: Brightness.dark,      // ✅ White icons (iOS)
      ),
      child: Scaffold(
        body: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              height: 130.h + MediaQuery.of(context).padding.top, // Adjusted to cover status bar
              color: AppColors.primary,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20.w,
                  top: 60.h + MediaQuery.of(context).padding.top, // Adjusted for status bar
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Take The Photo', // Placeholder text, adjust as per your UI
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            // Middle and Bottom Section (Combined with Background)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/camera_background.png',
                    ), // Replace with your background image
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Camera Rotate Icon (Top-Right)
                    Positioned(
                      top: 10.h,
                      right: 25.w,
                      child: GestureDetector(
                        onTap: () {
                          // Add camera rotate logic here
                        },
                        child: CircleAvatar(
                          radius: 22.r,
                          backgroundColor: Colors.white,
                          child: SvgPicture.asset(
                            'assets/icons/cameraswitch.svg', // Replace with your camera SVG
                            width: 36.w,
                            height: 36.h,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    // Image Selection Icon (Bottom-Left) - Updated to gallery_icon.svg and navigation
                    Positioned(
                      left: 40.w,
                      bottom: 35.h,
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed('/galleryscreen');
                        },
                        child: Container(
                          width: 36.w,
                          height: 36.h,
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/icons/gallery_icon.svg', // Updated to gallery_icon.svg
                              width: 40.w,
                              height: 40.h,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Click Button (Middle-Bottom, Centered) - Replaced with SVG icon and navigation to VideoReviewScreen
                    Positioned(
                      left: (MediaQuery.of(context).size.width - 65.w) / 2, // Adjusted for SVG size
                      bottom: 20.h,
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed('/videogallery'); // Navigate to VideoReviewScreen
                        },
                        child: SvgPicture.asset(
                          'assets/icons/camera_capture.svg', // Replace with your camera capture SVG
                          width: 65.w,
                          height: 65.h,
                          color: Colors.white, // Match original button color
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Text
          ],
        ),
      ),
    );
  }
}