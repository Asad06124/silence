import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';

final log = Logger();

class SignKey {
  final String assetPath;
  final String insertText;

  SignKey({required this.assetPath, required this.insertText});
}

class SignKeyboardController extends GetxController {
  final Rx<SignLanguageType> currentSignLanguage = SignLanguageType.english.obs;
  final RxBool isSignKeyboardVisible = false.obs;
  final RxBool isLoadingKeyboard = true.obs;
  final RxBool isRtlLanguage = false.obs; // ✅ NEW

  final RxList<SignKey> signs = <SignKey>[].obs;
  final RxList<SignKey> selectedSignKeys = <SignKey>[].obs;

  final ScrollController iconScrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    Future.delayed(Duration.zero, () => switchLanguage(currentSignLanguage.value));
  }

  Future<void> switchLanguage(SignLanguageType type) async {
    log.i('Switching language to: $type');
    isLoadingKeyboard.value = true;
    currentSignLanguage.value = type;

    // ✅ Flip icons only for Arabic
    isRtlLanguage.value = type == SignLanguageType.arabic;

    final folder = switch (type) {
      SignLanguageType.english => 'asl',
      SignLanguageType.arabic => 'arsl',
      SignLanguageType.israel => 'isl',
    };

    final iconPath = 'assets/keyboard/$folder';
    final manifestContent = await rootBundle.loadString('AssetManifest.json');
    final Map<String, dynamic> manifestMap = Map<String, dynamic>.from(
      await Future.value(manifestContent.isNotEmpty ? json.decode(manifestContent) : {}),
    );

    final iconFiles = manifestMap.keys
        .where((path) => path.startsWith(iconPath) && path.endsWith('.webp'))
        .toList();

    if (iconFiles.isEmpty) {
      log.w('No icons found in $iconPath');
    }

    final loadedSigns = iconFiles.map((path) {
      final filename = path.split('/').last.split('.').first;
      return SignKey(assetPath: path, insertText: filename);
    }).toList();

    log.i('Loaded ${loadedSigns.length} icons from $iconPath');
    signs.assignAll(loadedSigns);
    isLoadingKeyboard.value = false;
  }

  void toggleSignKeyboard() {
    isSignKeyboardVisible.value = !isSignKeyboardVisible.value;
    log.i('Toggled sign keyboard: ${isSignKeyboardVisible.value}');
  }

  void addIconToInput(String assetPath, String insertText) {
    if (assetPath == '__SPACE__') {
      selectedSignKeys.add(SignKey(assetPath: '__SPACE__', insertText: ' '));
      log.d('Added space to input');
    } else {
      log.d('Adding icon to input: $assetPath for "$insertText"');
      final signKey = SignKey(assetPath: assetPath, insertText: insertText);
      selectedSignKeys.add(signKey);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (iconScrollController.hasClients) {
        iconScrollController.animateTo(
          iconScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void removeLastIcon() {
    if (selectedSignKeys.isNotEmpty) {
      final removed = selectedSignKeys.removeLast();
      log.i('Removed last icon: ${removed.assetPath}');
    } else {
      log.w('No icons to remove');
    }
  }

  Future<void> sendIconsIfAny(String otherUid) async {
    if (selectedSignKeys.isEmpty) {
      log.w('No icons to send');
      return;
    }

    final iconIdentifiers = selectedSignKeys.map((sign) {
      if (sign.assetPath == '__SPACE__') return '__SPACE__';

      final parts = sign.assetPath.split('/');
      if (parts.length < 4) {
        log.w('Invalid asset path: ${sign.assetPath}');
        return 'unknown_icon';
      }
      final language = parts[2];
      final iconName = parts[3].replaceAll('.webp', '');
      final identifier = '${language}_$iconName';
      log.d('Built icon identifier: $identifier');
      return identifier;
    }).toList();

    log.i('Sending ${iconIdentifiers.length} icons: $iconIdentifiers');

    try {
      final chatController = Get.find<ChatController>(tag: otherUid);
      await chatController.sendMultipleIcons(iconIdentifiers);
      log.i('✅ Icons sent successfully');
    } catch (e, stack) {
      log.e('❌ Failed to send icons', error: e, stackTrace: stack);
    }

    selectedSignKeys.clear();
    log.i('Cleared selectedSignKeys');
  }

  @override
  void dispose() {
    iconScrollController.dispose();
    super.dispose();
  }
}
