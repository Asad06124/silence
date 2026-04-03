// lib/presentation/auth/create_account/view/create_account_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/auth/create account/viewmodel/create_Account_controller.dart';
import 'package:silence/presentation/auth/signup/widgets/custom_text_field.dart';
import 'package:silence/presentation/widgets/custom_button.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountController controller = Get.put(CreateAccountController());
    final TextEditingController nameController = TextEditingController();

    // Load existing user data once the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await controller.loadExistingUserData();
      if (controller.name.value.isNotEmpty) {
        nameController.text = controller.name.value;
      }
    });

    // Bind text controller updates to observable name
    nameController.addListener(() {
      controller.setName(nameController.text);
    });

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 40.h),

                /// Top Heading Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 20.h, right: 20.w, left: 20.w),
                      child: HeadingText(
                         easy.tr('create_last_step'), // "Last Simple Step"
                        color: AppColors.textPrimary,
                        align: TextAlign.start,
                        fontSize: 25.sp,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 30.h),

                /// Center Heading
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Column(
                    children: [
                      HeadingText(
                         easy.tr('create_your_profile'), // "Create Your Profile"
                        color: AppColors.textPrimary,
                        align: TextAlign.center,
                        fontSize: 23.sp,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                /// Profile Picture Placeholder
                Obx(() {
                  final hasLocalImage = controller.profileImage.value != null;
                  final hasNetworkImage = controller.profileImageUrl.value.isNotEmpty;

                  Widget imageWidget;
                  if (hasLocalImage) {
                    imageWidget = ClipOval(
                      child: Image.file(
                        File(controller.profileImage.value!.path),
                        width: 123.w,
                        height: 123.h,
                        fit: BoxFit.cover,
                      ),
                    );
                  } else if (hasNetworkImage) {
                    imageWidget = ClipOval(
                      child: Image.network(
                        controller.profileImageUrl.value,
                        width: 123.w,
                        height: 123.h,
                        fit: BoxFit.cover,
                      ),
                    );
                  } else {
                    imageWidget = SvgPicture.asset(
                      'assets/icons/person.svg',
                      width: 123.w,
                      height: 123.h,
                      fit: BoxFit.contain,
                    );
                  }

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 130.w,
                        height: 130.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                          border: Border.all(
                            color: AppColors.secondary,
                            width: 5.w,
                          ),
                        ),
                        child: Center(child: imageWidget),
                      ),
                      Positioned(
                        bottom: 4.h,
                        right: 12.w,
                        child: GestureDetector(
                          onTap: controller.pickProfileImage,
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.add,
                                size: 22.sp,
                                color: Color(0xFFBFB9B9),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),

                SizedBox(height: 10.h),

                /// Add Photo (optional)
                BodyText(
                   easy.tr('add_photo_optional'), // "Add Photo (optional)"
                  color: AppColors.textPrimary,
                  align: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                /// Add Details
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 30.w),
                      child: SubHeadingText(
                         easy.tr('add_details'), // "Add Details"
                        color: AppColors.textPrimary,
                        align: TextAlign.left,
                        fontSize: 20.sp,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                /// Username input
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: CustomTextField(
                    hintText:  easy.tr('enter_user_name'), // "Enter User Name"
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    width: double.infinity,
                  ),
                ),

                SizedBox(height: 60.h),

                /// Complete button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: Obx(
                    () => CustomButton(
                      text: controller.isLoading.value
                          ?  easy.tr('saving') // "Saving..."
                          :  easy.tr('complete'), // "Complete"
                      onPressed: controller.isLoading.value
                          ? () {}
                          : () {
                              controller.completeProfile();
                            },
                      backgroundColor: AppColors.textPrimary,
                      textColor: AppColors.textDark,
                    ),
                  ),
                ),

                SizedBox(height: 50.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
