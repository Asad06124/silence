import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/translation_controller.dart';
import 'package:easy_localization/easy_localization.dart' as easy;

class TranslationSelectionDialog extends StatefulWidget {
  final String messageId;
  final String messageText;
  final Function(String, String) onTranslationSelected;
  final String otherUid;
  final String type;

  const TranslationSelectionDialog({
    super.key,
    required this.messageId,
    required this.messageText,
    required this.onTranslationSelected,
    required this.otherUid,
    required this.type,
  });

  @override
  _TranslationSelectionDialogState createState() => _TranslationSelectionDialogState();
}

class _TranslationSelectionDialogState extends State<TranslationSelectionDialog> {
  bool isLoading = false;
  String? selectedLanguage;

  @override
  Widget build(BuildContext context) {
    final TranslationController translationController = Get.find<TranslationController>();
    final isIconType = widget.type == 'icon';

    Future<void> _handleTranslation(String targetLang, String languageName) async {
      if (isLoading) return;
      setState(() {
        isLoading = true;
        selectedLanguage = languageName;
      });

      try {
        String translated = widget.messageText;

        if (isIconType && ['en', 'ar', 'he'].contains(targetLang)) {
          final iconIds = widget.messageText.split(',').where((id) => id.isNotEmpty).toList();
          translated = await translationController.translateIconsToOtherText(iconIds, targetLang);
          if (translated.isEmpty) throw Exception('Failed to translate icons to text');
          translationController.storeTranslation(widget.messageId, translated, targetLang, 'text');
        } else if (isIconType && ['asl', 'arsl', 'isl'].contains(targetLang)) {
          await translationController.translateMessageToIcons(widget.messageId, widget.messageText, targetLang);
          translated = translationController.getTranslation(widget.messageId) ?? widget.messageText;
        } else {
          await translationController.translateMessage(widget.messageId, widget.messageText, targetLang);
          translated = translationController.getTranslation(widget.messageId) ?? widget.messageText;
        }

        await widget.onTranslationSelected(translated, languageName);
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        if (mounted) {
          setState(() => isLoading = false);
          Get.snackbar('Translation Error', 'Could not translate to $languageName. Please try again.');
        }
      }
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
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset("assets/icons/language.svg", width: 16.w, height: 16.h, color: AppColors.primary),
                        SizedBox(width: 8.w),
                        Text("Translation", style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600, fontSize: 18.sp, color: Colors.black)),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(Icons.close, size: 20.sp, color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text("Select target language", style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w400, fontSize: 15.sp, color: const Color(0xFF6B7280))),
                Divider(height: 32.h, color: const Color(0xFFE5E7EB)),

                if (isLoading)
                  Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        SizedBox(height: 8.h),
                        Text('Translating to $selectedLanguage...', style: TextStyle(fontFamily: "Poppins", fontSize: 14.sp, color: const Color(0xFF6B7280))),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.language, color: const Color(0xFF6B7280), size: 18.sp),
                          SizedBox(width: 8.w),
                          Text("Text Languages", style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w500, fontSize: 14.sp, color: const Color(0xFF6B7280))),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      _buildLanguageTile("English", "Translate to English", onTap: () => _handleTranslation('en', 'English')),
                      _buildLanguageTile("Arabic", "ترجمة إلى العربية", onTap: () => _handleTranslation('ar', 'Arabic')),
                      _buildLanguageTile("Hebrew", "תרגם לעברית", onTap: () => _handleTranslation('he', 'Hebrew')),

                      if (!isIconType)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(height: 32.h, color: const Color(0xFFE5E7EB)),
                            Row(
                              children: [
                                SvgPicture.asset("assets/icons/hand_icon.svg", width: 18.w, height: 18.h, color: AppColors.primary),
                                SizedBox(width: 6.w),
                                Text("Sign Languages", style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w500, fontSize: 13.sp, color: AppColors.primary)),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            _buildLanguageTile("American Sign Language", "ASL - English", icon: "assets/icons/hand_icon.svg", onTap: () => _handleTranslation('asl', 'American Sign Language')),
                            _buildLanguageTile("لغة الإشارة العربية", "Arabic Sign Language", icon: "assets/icons/hand_icon.svg", onTap: () => _handleTranslation('arsl', 'Arabic Sign Language')),
                            _buildLanguageTile("שפת הסימנים העברית", "Israeli Sign Language", icon: "assets/icons/hand_icon.svg", onTap: () => _handleTranslation('isl', 'Israeli Sign Language')),
                          ],
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(String title, String subtitle, {String? icon, VoidCallback? onTap}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              decoration: const BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
              child: Center(
                child: icon == null
                    ? const Icon(Icons.language, color: Color(0xFF6B7280), size: 20)
                    : SvgPicture.asset(icon, width: 16.w, height: 16.h, color: AppColors.primary),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w500, fontSize: 15.sp, color: Colors.black)),
                  Text(subtitle, style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w400, fontSize: 12.sp, color: const Color(0xFF6B7280))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
