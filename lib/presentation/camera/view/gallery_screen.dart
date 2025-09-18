import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample image paths using the specified image
    final List<String> imagePaths = List.generate(
      6,
      (index) => 'C:/Users/DELL/Desktop/silence/assets/images/user_profile.png',
    );

    return Scaffold(
      body: Column(
        children: [
          // Header with Layered Background
          Container(
            width: double.infinity,
            height: 100.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE5E7EB),
                  const Color(0xFF000000),
                  const Color(0xFFFFFFFF),
                  const Color(0xFF000000),
                  const Color(0xFF7A52C5),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(top: 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Cross Icon (Back Button)
                  Padding(
                    padding: EdgeInsets.only(left: 20.w),
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28.sp,
                      ),
                    ),
                  ),
                  // Gallery Text
                  Padding(
                    padding: EdgeInsets.only(left: 20.w),
                    child: Text(
                      'Gallery',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Next Text Button (Right)
                  Padding(
                    padding: EdgeInsets.only(right: 20.w),
                    child: GestureDetector(
                      onTap: () => Get.toNamed('/reviewmedia'),
                      child: Text(
                        'Next',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Image Grid
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 146.h, left: 10.w, right: 10.w),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10.w,
                  mainAxisSpacing: 10.h,
                  childAspectRatio: 142.5353240966797 / 130.30433654785156,
                ),
                itemCount: imagePaths.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 142.5353240966797.w,
                    height: 130.30433654785156.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      image: DecorationImage(
                        image: AssetImage(imagePaths[index]),
                        fit: BoxFit.cover,
                      ),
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