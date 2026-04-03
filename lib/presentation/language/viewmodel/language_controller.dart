import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

class LanguageController extends GetxController {
  var currentLocale = const Locale('en', 'US').obs;
  final Logger logger = Logger();
  SharedPreferences? _prefs; // Cache SharedPreferences

  @override
  void onInit() {
    super.onInit();
    _initPrefs();
    logger.i('LanguageController: Initialized');
  }

  Future<void> _initPrefs() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      logger.i('LanguageController: SharedPreferences initialized');
    } catch (e, s) {
      logger.e('LanguageController: Failed to initialize SharedPreferences', error: e, stackTrace: s);
    }
  }

  Future<void> loadSavedLanguage(BuildContext context) async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
      logger.i('LanguageController: SharedPreferences initialized in loadSavedLanguage');
    }
    final savedLang = _prefs!.getString('language');
    if (savedLang != null && savedLang.contains('_')) {
      final parts = savedLang.split('_');
      final locale = Locale(parts[0], parts[1]);
      await context.setLocale(locale);
      Get.updateLocale(locale);
      currentLocale.value = locale;
      logger.i('LanguageController: Loaded saved language - $locale');
    } else {
      final defaultLocale = const Locale('en', 'US');
      await context.setLocale(defaultLocale);
      Get.updateLocale(defaultLocale);
      currentLocale.value = defaultLocale;
      await _prefs!.setString('language', 'en_US');
      logger.i('LanguageController: No saved language, set default $defaultLocale');
    }
  }

  Future<void> changeLanguage(BuildContext context, Locale locale) async {
    final current = currentLocale.value;
    final isSameLocale = current.languageCode == locale.languageCode &&
        current.countryCode == locale.countryCode;

    if (!isSameLocale) {
      logger.i('LanguageController: Changing locale from $current to $locale');
      try {
        await context.setLocale(locale);
        Get.updateLocale(locale);
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
          logger.i('LanguageController: SharedPreferences initialized in changeLanguage');
        }
        await _prefs!.setString('language', '${locale.languageCode}_${locale.countryCode}');
        currentLocale.value = locale;
        logger.i('LanguageController: Locale changed to $locale and saved');
      } catch (e, s) {
        logger.e('LanguageController: Failed to change locale', error: e, stackTrace: s);
      }
    } else {
      logger.i('LanguageController: Same locale $locale, no change needed');
    }
  }
}