import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/profile/viewmodel/edit_profile_controller.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EditProfileController controller = Get.put(EditProfileController());

    // ✅ Updated save logic wrapper
    Future<void> _handleSaveProfile() async {
      await controller.saveProfileChanges();
      if (!controller.isLoading.value) {
        Get.snackbar(
          easy.tr('success'),
          easy.tr('Profile Updated Successfully'),
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
          duration: const Duration(seconds: 2),
        );
        Get.back(); // ✅ Pop to previous screen
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          easy.tr('edit_profile'),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            fontFamily: "DM Sans",
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 40.h),
                Stack(
                  children: [
                    Obx(() {
                      final imageUrl = controller.profileImage.value;
                      final double avatarRadius = 50.r;
                      final double avatarDiameter = avatarRadius * 2;

                      return CircleAvatar(
                        radius: avatarRadius,
                        backgroundColor: Colors.grey.shade200,
                        child: imageUrl.isEmpty
                            ? Icon(
                                Icons.person,
                                size: avatarRadius,
                                color: Colors.grey,
                              )
                            : ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  width: avatarDiameter,
                                  height: avatarDiameter,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Center(
                                    child: SizedBox(
                                      width: avatarRadius,
                                      height: avatarRadius,
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.person,
                                    size: avatarRadius,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                      );
                    }),
                    Positioned(
                      bottom: 0,
                      right: 4.w,
                      child: GestureDetector(
                        onTap: controller.pickImage,
                        child: CircleAvatar(
                          radius: 16.r,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 14.r,
                            backgroundColor: AppColors.primary,
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    easy.tr('enter_name'),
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
                TextField(
                  controller: controller.nameController,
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
                    hintText: easy.tr('enter_your_name'),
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
                SizedBox(
                  width: 358.w,
                  height: 52.h,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : _handleSaveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        controller.isLoading.value
                            ? easy.tr('saving')
                            : easy.tr('save_changes'),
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
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
          Obx(
            () => controller.isLoading.value
                ? Container(
                    color: Colors.white.withOpacity(0.7),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
