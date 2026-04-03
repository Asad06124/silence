import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: Column(
        children: [
          // Updated Header
          Container(
            width: double.infinity,
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // First row: Cross icon (forced to the left)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start, // Align icon to the start (left)
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                          onPressed: () => Get.back(),
                        ),
                        const Spacer(), // Pushes the icon to the left and fills remaining space
                      ],
                    ),

                    // Second row: Gallery text and Next button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: SubHeadingDm16('Gallery', color: Colors.white),
                        ),
                        TextButton(
                          onPressed: () {
                            Get.toNamed('reviewandshare');
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: SubHeadingDm16('Next', color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // The image now follows the header directly without any extra space
          Expanded(
            child: Container(
              color: Colors.white,
              child: Image.asset(
                'assets/images/gallery_image.png',
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      'Gallery Image Not Found',
                      style: TextStyle(fontSize: 16.sp, color: Colors.black),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}