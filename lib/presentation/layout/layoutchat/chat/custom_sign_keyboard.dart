import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/keyboard_controller.dart';


class SignLanguageKeyboard extends StatelessWidget {
  const SignLanguageKeyboard({super.key});

  @override
  Widget build(BuildContext context) {
    final signKeyboardController = Get.put(SignKeyboardController());

    return Obx(() {
      final signs = signKeyboardController.signs;

      return Container(
        height: 200.h, // Adjust for varying counts (e.g., 27 for israel)
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.primary.withOpacity(0.2))),
        ),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5, // Adjust for best fit (e.g., 5x4 for 20, 5x5+ for 27)
            mainAxisSpacing: 8.h,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1,
          ),
          itemCount: signs.length + 1, // +1 for close button
          itemBuilder: (context, index) {
            if (index == signs.length) {
              return GestureDetector(
                onTap: () => signKeyboardController.toggleSignKeyboard(),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: Icon(Icons.close, color: Colors.white, size: 24.sp),
                  ),
                ),
              );
            }

            final sign = signs[index];
            return GestureDetector(
              onTap: () => signKeyboardController.addIconToInput(sign.assetPath),

              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.primary.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Center(
                  child: Image.asset(
                    sign.assetPath,
                    width: 40.w,
                    height: 40.h,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.error, color: Colors.red),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}