import 'package:get/get.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';


class SignKey {
  final String assetPath;
  final String insertText; // Not used here, but kept for consistency

  SignKey({required this.assetPath, required this.insertText});
}

class SignKeyboardController extends GetxController {
  final Rx<SignLanguageType> currentSignLanguage = SignLanguageType.english.obs;
  final RxBool isSignKeyboardVisible = false.obs;

  // List of signs based on current language
  List<SignKey> get signs => _getSignsForType(currentSignLanguage.value);

  void toggleSignKeyboard() {
    isSignKeyboardVisible.value = !isSignKeyboardVisible.value;
  }

  void switchLanguage(SignLanguageType type) {
    currentSignLanguage.value = type;
  }

  // Send icon to ChatController
  void sendIcon(String assetPath) {
    final chatController = Get.find<ChatController>(tag: Get.arguments['otherUid'] as String? ?? '');
    chatController.sendIconMessage(assetPath);
    isSignKeyboardVisible.value = false; // Hide after sending
  }

  List<SignKey> _getSignsForType(SignLanguageType type) {
    String basePath = ''; // Initialize to avoid error
    int count = 0;
    switch (type) {
      case SignLanguageType.english:
        basePath = 'assets/signs/english/';
        count = 20;
        break;
      case SignLanguageType.israel:
        basePath = 'assets/signs/israel/';
        count = 27;
        break;
      case SignLanguageType.arabic:
        basePath = 'assets/signs/arabic/';
        count = 23;
        break;
    }

    return List.generate(count, (i) {
      final key = (i + 1).toString(); // e.g., "1", "2", ..., "20"
      return SignKey(
        assetPath: '$basePath$key.webp',
        insertText: '', // Not used
      );
    });
  }
}