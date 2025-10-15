import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  var currentLocale = const Locale('en', 'US').obs;

  // Call this on app start to load saved language
  Future<void> loadSavedLanguage(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language');
    if (savedLang != null && savedLang.contains('_')) {
      final parts = savedLang.split('_');
      final locale = Locale(parts[0], parts[1]);
      await context.setLocale(locale);
      Get.updateLocale(locale);
      currentLocale.value = locale;
    }
  }

  // Call this when user selects new language
  Future<void> changeLanguage(BuildContext context, Locale locale) async {
    if (locale != currentLocale.value) {
      // Update EasyLocalization
      await context.setLocale(locale);

      // Update GetX locale
      Get.updateLocale(locale);

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', '${locale.languageCode}_${locale.countryCode}');

      // Update reactive variable
      currentLocale.value = locale;
    }
  }
}
