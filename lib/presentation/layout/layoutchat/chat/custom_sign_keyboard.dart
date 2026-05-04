import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/keyboard_controller.dart';
import 'package:silence/presentation/widgets/language_selection_dialogue.dart';

class SignLanguageKeyboard extends StatelessWidget {
  const SignLanguageKeyboard({super.key});

  @override
  Widget build(BuildContext context) {
    final signKeyboardController = Get.put(SignKeyboardController());

    return Obx(() {
      if (signKeyboardController.isLoadingKeyboard.value) {
        return SizedBox(
          height: 220.h,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      final signs = signKeyboardController.signs;
      final isRtl = signKeyboardController.isRtlLanguage.value;

      return SizedBox(
        height: 220.h,
        child: GridView.count(
          crossAxisCount: 8,
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
          mainAxisSpacing: 6.h,
          crossAxisSpacing: 6.w,
          childAspectRatio: 1,
          children: [
            // Sign icons
            ...signs.map(
              (sign) => GestureDetector(
                onTap: () => signKeyboardController.addIconToInput(
                  sign.assetPath,
                  sign.insertText,
                ),
                child: Image.asset(
                  sign.assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.error, color: AppColors.primary),
                ),
              ),
            ),

            // Space button
            GestureDetector(
              onTap: () =>
                  signKeyboardController.addIconToInput('__SPACE__', ' '),
              child: Icon(
                Icons.space_bar,
                color: AppColors.primary,
                size: 36.sp,
              ),
            ),

            // Backspace button
            GestureDetector(
              onTap: () => signKeyboardController.removeLastIcon(),
              child: Icon(
                Icons.backspace,
                color: AppColors.primary,
                size: 30.sp,
              ),
            ),

            // Language switcher
            GestureDetector(
              onTap: () {
                final otherUid = Get.arguments is Map
                    ? Get.arguments['otherUid'] as String? ?? ''
                    : '';
                final chatController = Get.find<ChatController>(tag: otherUid);
                final scrollOffset = chatController.scrollController.hasClients
                    ? chatController.scrollController.offset
                    : 0.0;

                showDialog(
                  context: context,
                  builder: (_) => LanguageSelectionDialog(
                    onLanguageSelected: (SignLanguageType type) {
                      signKeyboardController.switchLanguage(type);
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (chatController.scrollController.hasClients) {
                          chatController.scrollController.jumpTo(scrollOffset);
                        }
                      });
                    },
                  ),
                );
              },
              child: Icon(
                Icons.keyboard,
                color: AppColors.primary,
                size: 36.sp,
              ),
            ),

            // Close button
            GestureDetector(
              onTap: () => signKeyboardController.toggleSignKeyboard(),
              child: Icon(Icons.close, color: AppColors.primary, size: 36.sp),
            ),
          ],
        ),
      );
    });
  }
}
