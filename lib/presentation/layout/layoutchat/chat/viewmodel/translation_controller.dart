import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/services/chat/translation_service.dart';
import 'dart:developer' as developer;

class TranslationController extends GetxController {
  final box = GetStorage();
  final Map<String, String> messageTranslations = <String, String>{}.obs;
  final Map<String, String> messageLanguages = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadStoredTranslations();
  }

  void _loadStoredTranslations() {
    final keys = box.getKeys() as Iterable<String>;
    keys.where((key) => key.startsWith('translation_')).forEach((key) {
      final data = box.read(key);
      if (data != null) {
        final messageId = key.replaceFirst('translation_', '');
        messageTranslations[messageId] = data['text'];
        messageLanguages[messageId] = data['lang'];
      }
    });
  }

  Future<void> translateMessage(String messageId, String text, String targetLang) async {
    try {
      final translated = await TranslationService.translateText(text, targetLang);
      messageTranslations[messageId] = translated;
      messageLanguages[messageId] = targetLang;
      box.write("translation_$messageId", {"text": translated, "lang": targetLang});
      developer.log('Translated $text to $translated for messageId: $messageId', name: 'TranslationController');
    } catch (e) {
      developer.log("❌ Error translating online: $e", name: 'TranslationController');
      const Map<String, Map<String, String>> offlineDict = {
        'en': {'hello': 'hello', 'how are you': 'how are you'},
        'ar': {'hello': 'مرحبا', 'how are you': 'كيف حالك'},
        'he': {'hello': 'שלום', 'how are you': 'מה שלומך'},
      };
      final langDict = offlineDict[targetLang] ?? {};
      final offlineTranslated = langDict[text.toLowerCase()] ?? text;
      messageTranslations[messageId] = offlineTranslated;
      messageLanguages[messageId] = targetLang;
      Get.snackbar('Offline Mode', 'Using offline translation');
    }
  }

  void clearTranslation(String messageId) {
    messageTranslations.remove(messageId);
    messageLanguages.remove(messageId);
    box.remove("translation_$messageId");
  }

  String? getTranslation(String messageId) {
    return messageTranslations[messageId];
  }


  String? getLanguage(String messageId) {
    final langCode = messageLanguages[messageId];
    if (langCode == null) return null;
    const languageMap = {
      'en': 'English',
      'ar': 'العربية',
      'he': 'עברית',
    };
    return languageMap[langCode];
  }
}