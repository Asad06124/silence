import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            height: 130.h,
            color: AppColors.primary,
            child: Padding(
              padding: EdgeInsets.only(left: 20.w, top: 60.h), // Move text to right and down
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Take the photo', // Placeholder text, adjust as per your UI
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
                  image: AssetImage('assets/images/camera_background.png'), // Replace with your background image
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
                  // Image Selection Icon (Bottom-Left)
                  Positioned(
                    left: 40.w,
                    bottom: 35.h,
                    child: GestureDetector(
                      onTap: () {
                        // Add gallery open logic here
                        Get.toNamed('/gallery'); // Example navigation
                      },
                      child: Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          border: Border.all(width: 2.w, color: Colors.grey),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/image_selection.svg', // Replace with your image selection SVG
                            width: 40.w,
                            height: 40.h,
                            //color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Click Button (Middle-Bottom, Centered)
                  Positioned(
                    left: (MediaQuery.of(context).size.width - 77.44000244140625.w) / 2,
                    bottom: 20.h,
                    child: Container(
                      width: 77.44000244140625.w,
                      height: 72.76923370361328.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(width: 1.5.w, color: Colors.grey),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 65.w, // Inner circle for the gap effect
                          height: 65.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(width: 1.5.w, color: Colors.grey),
                          ),
                        ),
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
    );
  }
}