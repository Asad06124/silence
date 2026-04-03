import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/services/chat/translation_service.dart';

class TranslationController extends GetxController {
  final box = GetStorage();
  final Map<String, String> messageTranslations = <String, String>{}.obs;
  final Map<String, String> messageLanguages = <String, String>{}.obs;
  final Map<String, String> messageTranslationTypes = <String, String>{}.obs;

  final log = Logger(printer: PrettyPrinter(methodCount: 2));

  @override
  void onInit() {
    super.onInit();
    _loadStoredTranslations();
  }

  void _loadStoredTranslations() {
    log.i("Loading stored translations from GetStorage...");
    final keys = box.getKeys();
    for (var key in keys) {
      if (key.startsWith('translation_')) {
        final data = box.read(key);
        if (data != null) {
          final messageId = key.replaceFirst('translation_', '');
          messageTranslations[messageId] = data['text'];
          messageLanguages[messageId] = data['lang'];
          messageTranslationTypes[messageId] = data['type'] ?? 'text';
          log.i(
            "Restored translation for $messageId (${data['lang']}, ${data['type']})",
          );
        }
      }
    }
  }

  // TEXT TRANSLATION
  Future<void> translateMessage(
    String messageId,
    String text,
    String targetLang,
  ) async {
    log.i("Translating messageId=$messageId → $targetLang (text)");
    try {
      if (text.isEmpty) {
        log.w("Empty text provided for translation, returning original");
        storeTranslation(messageId, text, targetLang, 'text');
        return;
      }
      final translated = await TranslationService.translateText(
        text,
        targetLang,
      );
      storeTranslation(messageId, translated, targetLang, 'text');
      log.i("Text translation done: '$text' → '$translated' ($targetLang)");
    } catch (e, st) {
      log.e("Online translation failed", error: e, stackTrace: st);
      const Map<String, Map<String, String>> offlineDict = {
        'en': {
          'hello': 'hello',
          'how are you': 'how are you',
          'abcvs': 'abcvs',
          'groeju': 'hello',
        },
        'ar': {
          'hello': 'مرحبا',
          'how are you': 'كيف حالك',
          'abcvs': 'أبكفس',
          'groeju': 'مرحبا',
        },
        'he': {
          'hello': 'שלום',
          'how are you': 'מה שלומך',
          'abcvs': 'אבקוס',
          'groeju': 'שלום',
        },
      };
      final langDict = offlineDict[targetLang] ?? {};
      final offlineTranslated = langDict[text.toLowerCase()] ?? text;
      storeTranslation(messageId, offlineTranslated, targetLang, 'text');
      Get.closeAllSnackbars();
      Get.snackbar('Offline Mode', 'Using offline translation');
    }
  }

  // ICON TRANSLATION
  Future<void> translateMessageToIcons(
    String messageId,
    String text,
    String targetLang,
  ) async {
    log.i("Translating messageId=$messageId → $targetLang (icons)");
    try {
      final iconIds = await translateTextToIconsInOtherLang(text, targetLang);
      if (iconIds.isEmpty) {
        log.w("No icons found for '$text' in $targetLang");
        Get.closeAllSnackbars();
        Get.snackbar('Error', 'No sign-language icons found for this text');
        return;
      }
      final iconString = iconIds.join(',');
      storeTranslation(messageId, iconString, targetLang, 'icon');
      log.i("Icon translation complete: $iconString");
    } catch (e, st) {
      log.e("Failed to translate to icons", error: e, stackTrace: st);
      Get.closeAllSnackbars();
      Get.snackbar('Error', 'Failed to translate to sign language');
    }
  }

  void storeTranslation(
    String messageId,
    String translated,
    String lang,
    String type,
  ) {
    messageTranslations[messageId] = translated;
    messageLanguages[messageId] = lang;
    messageTranslationTypes[messageId] = type;
    box.write("translation_$messageId", {
      "text": translated,
      "lang": lang,
      "type": type,
    });
    log.d(
      "Stored translation: messageId=$messageId, text=$translated, lang=$lang, type=$type",
    );
  }

  void clearTranslation(String messageId) {
    messageTranslations.remove(messageId);
    messageLanguages.remove(messageId);
    messageTranslationTypes.remove(messageId);
    box.remove("translation_$messageId");
    log.w("Cleared translation for $messageId");
  }

  String? getTranslation(String messageId) => messageTranslations[messageId];
  String? getTranslationType(String messageId) =>
      messageTranslationTypes[messageId];

  String? getLanguage(String messageId) {
    final langCode = messageLanguages[messageId];
    if (langCode == null) return null;
    const languageMap = {
      'en': 'English',
      'ar': 'Arabic',
      'he': 'Hebrew',
      'asl': 'American Sign Language',
      'arsl': 'Arabic Sign Language',
      'isl': 'Israeli Sign Language',
    };
    return languageMap[langCode];
  }

  Future<String> translateIconsToText(
    List<String> iconIds,
    String language,
  ) async {
    final folder = _getFolderFromLang(language);
    log.d("Loading icon map for $folder...");

    final jsonString = await rootBundle.loadString(
      'assets/mapping/$folder.json',
    );
    final Map<String, dynamic> mapping = json.decode(jsonString);

    // Build reverse map: "ic_a" → "a", "ic_a_iw" → "א", etc.
    final reverseMap = {
      for (var entry in mapping.entries)
        entry.value.replaceAll('.webp', ''): entry.key,
    };

    final letters = iconIds
        .map((id) {
          if (id.isEmpty) return null;

          final parts = id.split('_');
          // Extract everything after the language prefix: e.g. "asl_ic_a" → "ic_a", "isl_ic_a_iw" → "ic_a_iw"
          final key = parts.length >= 2 ? parts.sublist(1).join('_') : '';

          final letter = reverseMap[key];
          if (letter == null) {
            log.w("❌ No mapping found for icon ID: $id → key: $key");
          }
          return letter;
        })
        .whereType<String>()
        .join();

    log.i("✅ Icon→Text result: $letters");
    return letters.isEmpty ? '' : letters;
  }

Future<List<String>> translateTextToIcons(String text, String targetLang) async {
  final folder = _getFolderFromLang(targetLang);
  log.d("Loading $folder.json for icon conversion...");
  final jsonString = await rootBundle.loadString('assets/mapping/$folder.json');
  final Map<String, dynamic> mapping = json.decode(jsonString);

  final words = text.trim().split(RegExp(r'\s+'));
  final iconIds = <String>[];

  final isRtl = ['ar', 'arsl', 'he', 'isl'].contains(targetLang);

  for (final word in words) {
    final cleanWord = word.replaceAll(RegExp(r'[^a-z\u0600-\u06FF\u0590-\u05FF]'), '');

    // Step 1: Get letters in original order
    final letters = cleanWord.split('');

    // Step 2: For RTL, reverse letters (because signing is LTR)
    final displayLetters = isRtl ? letters.reversed.toList() : letters;

    // Step 3: Map to icons
    for (final char in displayLetters) {
      final iconFile = mapping[char];
      if (iconFile != null) {
        final iconName = iconFile.replaceAll('.webp', '');
        final iconId = folder == 'isl' ? '${folder}_${iconName}' : '${folder}_$iconName';
        iconIds.add(iconId);
      }
    }

    iconIds.add('__NEWLINE__');
  }

  if (iconIds.isNotEmpty && iconIds.last == '__NEWLINE__') {
    iconIds.removeLast();
  }

  log.i("Text to Icon result: ${iconIds.join(',')}");
  return iconIds;
}
  Future<List<String>> translateTextToIconsInOtherLang(
    String text,
    String targetLang,
  ) async {
    try {
      log.i("Translating '$text' → $targetLang for icon mapping...");

      // Map sign language codes to their corresponding text language codes
      final textLang = _getTextLangFromSignLang(targetLang);

      // Translate the text to the target spoken language
      final translated = await TranslationService.translateText(text, textLang);
      log.i("Translated text: $translated");

      // Proceed to icon mapping using the translated text
      return await translateTextToIcons(translated, targetLang);
    } catch (e, st) {
      log.e(
        "Failed to translate text for icon mapping",
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  Future<String> translateIconsToOtherText(
    List<String> iconIds,
    String targetLang,
  ) async {
    try {
      // Step 1: Convert icons to native text (e.g. ASL → English)
      final nativeLang = iconIds.isNotEmpty
          ? iconIds[0].startsWith('asl_')
                ? 'en'
                : iconIds[0].startsWith('arsl_')
                ? 'ar'
                : iconIds[0].startsWith('isl_')
                ? 'he'
                : 'en'
          : 'en';

      final nativeText = await translateIconsToText(iconIds, nativeLang);
      if (nativeText.isEmpty) {
        log.w("Failed to extract text from icons");
        return '';
      }

      // Step 2: Translate extracted text to target language
      if (targetLang == nativeLang) {
        log.i("Target language matches native language. Skipping translation.");
        return nativeText;
      }

      final tempMessageId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      await translateMessage(tempMessageId, nativeText, targetLang);
      final translated = getTranslation(tempMessageId) ?? nativeText;
      clearTranslation(tempMessageId);

      log.i("Icon→Text→Translated result: $translated");
      return translated;
    } catch (e, st) {
      log.e(
        "Failed to translate icons to other text",
        error: e,
        stackTrace: st,
      );
      return '';
    }
  }

  // Helper method to map sign language codes to spoken language codes
  String _getTextLangFromSignLang(String langCode) {
    switch (langCode) {
      case 'asl':
        return 'en';
      case 'arsl':
        return 'ar';
      case 'isl':
        return 'he';
      default:
        log.w("Unknown sign language code '$langCode', defaulting to English");
        return 'en';
    }
  }

  String _getFolderFromLang(String langCode) {
    switch (langCode) {
      case 'en':
      case 'asl':
        return 'asl';
      case 'ar':
      case 'arsl':
        return 'arsl';
      case 'he':
      case 'isl':
        return 'isl';
      default:
        return 'asl';
    }
  }
}
