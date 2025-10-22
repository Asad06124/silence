import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/translation_controller.dart';

class TranslationSelectionDialog extends StatelessWidget {
  final String messageId; // Use messageId instead of message text
  final String messageText; // Original message text to translate
  final Function(String, String) onTranslationSelected; // Callback with translated text and language name
  final String otherUid; // Added to find the controller with tag

  const TranslationSelectionDialog({
    super.key,
    required this.messageId,
    required this.messageText,
    required this.onTranslationSelected,
    required this.otherUid,
  });

  @override
  Widget build(BuildContext context) {
    final ChatController chatController = Get.find<ChatController>(tag: otherUid);
    final TranslationController translationController = Get.find<TranslationController>();

    Future<String> translateOffline(String text, String targetLang) async {
      const Map<String, Map<String, String>> offlineDict = {
        'en': {'hello': 'hello', 'how are you': 'how are you'},
        'ar': {'hello': 'مرحبا', 'how are you': 'كيف حالك'},
        'he': {'hello': 'שלום', 'how are you': 'מה שלומך'},
      };
      final langDict = offlineDict[targetLang] ?? {};
      return langDict[text.toLowerCase()] ?? text; // Return original if not found
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: SingleChildScrollView(
        child: Container(
          width: 180.w,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/language.svg",
                          width: 16.w,
                          height: 16.h,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Translation",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 18.sp,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    // Enhanced GestureDetector with larger tappable area
                    GestureDetector(
                      onTap: () {
                        print("Close icon tapped"); // Debug print to confirm tap
                        if (Get.isDialogOpen ?? false) Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(Icons.close, size: 20.sp, color: Colors.black),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),
                Text(
                  "Select target language",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    fontSize: 15.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                Divider(height: 32.h, color: const Color(0xFFE5E7EB)),

                /// Text Languages
                _buildLanguageTile("English", "Translate to English", onTap: () async {
                  Get.dialog(
                    const Center(child: CircularProgressIndicator()),
                    barrierDismissible: false,
                  );
                  try {
                    await translationController.translateMessage(messageId, messageText, 'en');
                    final translated = translationController.getTranslation(messageId) ?? messageText;
                    onTranslationSelected(translated, 'English');
                  } catch (e) {
                    final translated = await translateOffline(messageText, 'en');
                    translationController.messageTranslations[messageId] = translated;
                    translationController.messageLanguages[messageId] = 'en';
                    Get.snackbar('Offline Mode', 'Using offline translation');
                    onTranslationSelected(translated, 'English');
                  }
                  if (Get.isDialogOpen ?? false) Get.back(); // Close loading
                  if (Get.isDialogOpen ?? false) Get.back(); // Close translation dialog
                }),
                _buildLanguageTile("Arabic", "ترجمة إلى العربية", onTap: () async {
                  Get.dialog(
                    const Center(child: CircularProgressIndicator()),
                    barrierDismissible: false,
                  );
                  try {
                    await translationController.translateMessage(messageId, messageText, 'ar');
                    final translated = translationController.getTranslation(messageId) ?? messageText;
                    onTranslationSelected(translated, 'Arabic');
                  } catch (e) {
                    final translated = await translateOffline(messageText, 'ar');
                    translationController.messageTranslations[messageId] = translated;
                    translationController.messageLanguages[messageId] = 'ar';
                    Get.snackbar('Offline Mode', 'Using offline translation');
                    onTranslationSelected(translated, 'Arabic');
                  }
                  if (Get.isDialogOpen ?? false) Get.back(); // Close loading
                  if (Get.isDialogOpen ?? false) Get.back(); // Close translation dialog
                }),
                _buildLanguageTile("Hebrew", "תרגם לעברית", onTap: () async {
                  Get.dialog(
                    const Center(child: CircularProgressIndicator()),
                    barrierDismissible: false,
                  );
                  try {
                    await translationController.translateMessage(messageId, messageText, 'he');
                    final translated = translationController.getTranslation(messageId) ?? messageText;
                    onTranslationSelected(translated, 'Hebrew');
                  } catch (e) {
                    final translated = await translateOffline(messageText, 'he');
                    translationController.messageTranslations[messageId] = translated;
                    translationController.messageLanguages[messageId] = 'he';
                    Get.snackbar('Offline Mode', 'Using offline translation');
                    onTranslationSelected(translated, 'Hebrew');
                  }
                  if (Get.isDialogOpen ?? false) Get.back(); // Close loading
                  if (Get.isDialogOpen ?? false) Get.back(); // Close translation dialog
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(String title, String subtitle, {VoidCallback? onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: GestureDetector(
        onTap: onTap ?? () => Get.back(),
        child: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.language,
                  color: Color(0xFF6B7280),
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500,
                      fontSize: 15.sp,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}