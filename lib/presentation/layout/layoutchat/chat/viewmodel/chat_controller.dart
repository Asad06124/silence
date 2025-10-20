import 'dart:async';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'dart:developer' as developer;

import 'package:translator/translator.dart';

class ChatController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  String? get currentUid => _repo.currentUid;
  final String otherUid;

  ChatController({required this.otherUid});

  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = true.obs;
  final Rxn<AppUser> otherUser = Rxn<AppUser>();
  final Rx<DateTime?> currentDate = Rx<DateTime?>(null);

  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  StreamSubscription<List<MessageModel>>? _messagesSub;
  StreamSubscription<AppUser>? _otherUserSub;

  @override
  void onInit() {
    super.onInit();
    _initStreams();
  }

  Future<void> _initStreams() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      developer.log('⛔ Skipping chat listeners: no user signed in', name: 'ChatController');
      return;
    }

    if (otherUid.isEmpty) {
      Get.snackbar('Error', 'Invalid chat: user ID is empty');
      return;
    }

    await _repo.ensureChatWith(otherUid);

    await _messagesSub?.cancel();
    await _otherUserSub?.cancel();

    _messagesSub = _repo.messagesStream(otherUid).listen((list) async {
      messages.assignAll(list);
      if (isLoading.value) {
        isLoading.value = false;
      }
      if (list.isNotEmpty) {
        await _repo.markRead(otherUid);
        currentDate.value = DateTime(
          list.first.timestamp.year,
          list.first.timestamp.month,
          list.first.timestamp.day,
        );
      }
      await Future.delayed(const Duration(milliseconds: 100));
      scrollToBottom();
    });

    _otherUserSub = _repo.otherUserStream(otherUid).listen((u) {
      otherUser.value = u;
      developer.log('Fetched user data for $otherUid: ${u.toJson()}', name: 'ChatController');
    });
  }

  void updateCurrentDate(int firstVisibleIndex) {
    if (messages.isEmpty || firstVisibleIndex < 0 || firstVisibleIndex >= messages.length) return;
    final message = messages[firstVisibleIndex];
    currentDate.value = DateTime(
      message.timestamp.year,
      message.timestamp.month,
      message.timestamp.day,
    );
    developer.log('Updated current date: ${currentDate.value}', name: 'ChatController');
  }

  void scrollToBottom() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> sendTextMessage() async {
    final text = inputController.text.trim();
    if (text.isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();
    inputController.clear();

    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: FirebaseAuth.instance.currentUser!.uid,
      text: text,
      type: 'text',
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(optimistic);
    scrollToBottom();

    try {
      await _repo.sendText(otherUid, text);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e');
    }
  }

  Future<void> sendMediaMessage(XFile file, String mediaType) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${mediaType}_${currentUid}';
      final storageRef = FirebaseStorage.instance.ref().child('chat_media/$otherUid/$fileName');

      final uploadTask = await storageRef.putFile(File(file.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      final optimistic = MessageModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        senderId: currentUid!,
        text: downloadUrl,
        type: mediaType,
        timestamp: DateTime.now(),
        isRead: false,
      );

      messages.add(optimistic);
      scrollToBottom();

      await _repo.sendText(otherUid, downloadUrl, type: mediaType);
      developer.log('Sent $mediaType message with URL: $downloadUrl', name: 'ChatController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send media: $e');
      developer.log('Error sending media: $e', name: 'ChatController');
    }
  }

  // ... (keep existing imports and code unchanged until sendIconMessage)

Future<void> sendIconMessage(String iconIdentifier) async {
  try {
    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}_${iconIdentifier.hashCode}',
      senderId: currentUid!,
      text: iconIdentifier, // Use iconIdentifier directly
      type: 'icon',
      iconIdentifier: iconIdentifier, // Store as is
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(optimistic);
    scrollToBottom();

    await _repo.sendText(otherUid, iconIdentifier, type: 'icon');
    developer.log('Icon sent: $iconIdentifier', name: 'ChatController');
  } catch (e) {
    Get.snackbar('Error', 'Failed to send icon: $e');
    developer.log('Error sending icon: $e', name: 'ChatController');
  }
}

// ... (keep remaining code unchanged, including sendMultipleIcons)
  // Called when user presses Enter after selecting an icon
Future<void> sendSelectedIconOnEnter(String? iconIdentifier) async {
  if (iconIdentifier == null || iconIdentifier.isEmpty) return;

  try {
    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: currentUid!,
      text: iconIdentifier,
      type: 'icon',
      iconIdentifier: iconIdentifier,
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(optimistic);
    scrollToBottom();

    await _repo.sendText(otherUid, iconIdentifier, type: 'icon');
    developer.log('Icon sent via Enter: $iconIdentifier', name: 'ChatController');
  } catch (e) {
    Get.snackbar('Error', 'Failed to send icon via Enter: $e');
    developer.log('Error sending icon via Enter: $e', name: 'ChatController');
  }
}


  // New method to send multiple icons
// ... (keep existing imports and code unchanged until sendMultipleIcons)

// ... (keep existing imports and code unchanged until sendMultipleIcons)

Future<void> sendMultipleIcons(List<String> iconIdentifiers) async {
  try {
    if (iconIdentifiers.isEmpty) return;

    final combinedIdentifier = iconIdentifiers.join(','); // Combine into single string
    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: currentUid!,
      text: combinedIdentifier,
      type: 'icon',
      iconIdentifier: combinedIdentifier,
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(optimistic);
    scrollToBottom();

    await _repo.sendText(otherUid, combinedIdentifier, type: 'icon');
    developer.log('Multiple icons sent: $combinedIdentifier', name: 'ChatController');
  } catch (e) {
    Get.snackbar('Error', 'Failed to send multiple icons: $e');
    developer.log('Error sending multiple icons: $e', name: 'ChatController');
  }
}




// code for translation
Future<String> translateMessage(String text, String toLanguage) async {
    final translator = GoogleTranslator();
    final translation = await translator.translate(text, to: toLanguage);
    return translation.text;
  }

// ... (keep remaining code unchanged)

// ... (keep remaining code unchanged)

  @override
  void onClose() {
    _messagesSub?.cancel();
    _otherUserSub?.cancel();
    inputController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}