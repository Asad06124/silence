import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';

class SignKey {
  final String assetPath;
  final String insertText;

  SignKey({required this.assetPath, required this.insertText});
}

class SignKeyboardController extends GetxController {
  final Rx<SignLanguageType> currentSignLanguage = SignLanguageType.english.obs;
  final RxBool isSignKeyboardVisible = false.obs;
  final RxBool isLoadingKeyboard = false.obs;

  final RxList<Widget> selectedIcons = <Widget>[].obs;
  final RxList<String> selectedIconIdentifiers = <String>[].obs;

  final ScrollController iconScrollController = ScrollController();

  List<SignKey> get signs => _getSignsForType(currentSignLanguage.value);

  @override
  void onInit() {
    super.onInit();
    _precacheAllSigns();
  }

  void _precacheAllSigns() {
    final context = Get.context;
    if (context == null) return;

    for (final type in SignLanguageType.values) {
      final signs = _getSignsForType(type);
      for (final sign in signs) {
        precacheImage(AssetImage(sign.assetPath), context);
      }
    }
  }

  void toggleSignKeyboard() {
    isSignKeyboardVisible.value = !isSignKeyboardVisible.value;
  }

  Future<void> switchLanguage(SignLanguageType type) async {
    isLoadingKeyboard.value = true;
    await Future.delayed(const Duration(milliseconds: 150));
    currentSignLanguage.value = type;
    isLoadingKeyboard.value = false;
  }

  void addIconToInput(String assetPath) {
    final chatController = Get.find<ChatController>(
      tag: Get.arguments['otherUid'] as String? ?? '',
    );

    final iconWidget = Image.asset(
      assetPath,
      width: 40.w,
      height: 40.h,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.error, color: Colors.red),
    );

    final parts = assetPath.split('/');
    if (parts.length < 4) return;
    final language = parts[2];
    final index = parts[3].replaceAll('.webp', '');
    final iconIdentifier = '${language}_$index';

    selectedIcons.add(iconWidget);
    selectedIconIdentifiers.add(iconIdentifier);

    chatController.inputController.clear();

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

  Future<void> sendIconsIfAny(String otherUid) async {
    if (selectedIconIdentifiers.isEmpty) return;
    final chatController = Get.find<ChatController>(tag: otherUid);
    final iconIdentifiers = selectedIconIdentifiers.toList();

    await chatController.sendMultipleIcons(iconIdentifiers);
    selectedIcons.clear();
    selectedIconIdentifiers.clear();
    chatController.inputController.clear();
  }

  List<SignKey> _getSignsForType(SignLanguageType type) {
    String basePath = '';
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
      final key = (i + 1).toString();
      return SignKey(
        assetPath: '$basePath$key.webp',
        insertText: '',
      );
    });
  }

  @override
  void dispose() {
    iconScrollController.dispose();
    super.dispose();
  }
}
