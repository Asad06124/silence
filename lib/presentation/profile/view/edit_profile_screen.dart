import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // Android → black icons
          statusBarBrightness: Brightness.light,   // iOS → dark text
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            fontFamily: "DM Sans",
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 40.h),

              // Profile avatar with camera icon
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50.r,
                    child: SvgPicture.asset(
                      "assets/icons/profile_avatar.svg",
                      width: 95.w,
                      height: 95.h,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4.w,
                    child: CircleAvatar(
                      radius: 16.r,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 14.r,
                        backgroundColor: const Color(0xFF9C6ADE),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 40.h),

              // Enter Name label
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Enter Name",
                  style: TextStyle(
                    fontFamily: "DM Sans",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                    height: 1.0,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 8.h),

              // Text field
              TextField(
                style: TextStyle(
                  fontFamily: "DM Sans",
                  fontWeight: FontWeight.w500,
                  fontSize: 15.sp,
                  height: 1.0,
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF6F6F6),
                  hintText: "Enter your name",
                  hintStyle: TextStyle(
                    fontFamily: "DM Sans",
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                    height: 1.0,
                    color: Colors.grey,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 16.h,
                    horizontal: 16.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 160.h),

              // Save button
              SizedBox(
                width: 358.w,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C6ADE), // Primary color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Text(
                    "Save Changes",
                    style: TextStyle(
                      fontFamily: "DM Sans",
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                      color: Colors.white,
                      height: 24 / 18,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}
