import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/core/services/chat/block_service.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/translation_controller.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'dart:developer' as developer;


class ChatController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  String? get currentUid => _repo.currentUid;
  final String otherUid;

  ChatController({required this.otherUid});
  final BlockService blockService = BlockService();

  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = true.obs;
  final Rxn<AppUser> otherUser = Rxn<AppUser>();
  final Rx<DateTime?> currentDate = Rx<DateTime?>(null);
  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final box = GetStorage();
  StreamSubscription<List<MessageModel>>? _messagesSub;
  StreamSubscription<AppUser>? _otherUserSub;

  final TranslationController translationController = Get.find<TranslationController>();
final RxBool isBlockedByMe = false.obs;
final RxBool isBlockedByOther = false.obs;
  

  @override
  void onInit() {
    super.onInit();
    _initStreams();
    checkBlockStatus();
  }

  Future<void> _initStreams() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || otherUid.isEmpty) {
      developer.log('⛔ Skipping chat listeners: invalid user or UID', name: 'ChatController');
      return;
    }

    await _repo.ensureChatWith(otherUid);
    await _messagesSub?.cancel();
    await _otherUserSub?.cancel();

    _messagesSub = _repo.messagesStream(otherUid).listen((list) async {
      final isSame = list.length == messages.length &&
          list.every((msg) => messages.any((m) => m.id == msg.id));

      if (!isSame) {
        messages.assignAll(list);
      }

      if (isLoading.value) isLoading.value = false;

      await _repo.markRead(otherUid);

      // Only scroll if user is near bottom
      if (_isNearBottom()) {
        await Future.delayed(const Duration(milliseconds: 50));
        scrollToBottom();
      }
    });

    _otherUserSub = _repo.otherUserStream(otherUid).listen((u) {
      otherUser.value = u;
      developer.log('Fetched user data for $otherUid: ${u.toJson()}', name: 'ChatController');
    });
  }

  bool _isNearBottom() {
    if (!scrollController.hasClients) return false;
    final maxScroll = scrollController.position.maxScrollExtent;
    final current = scrollController.offset;
    return (maxScroll - current) < 100;
  }

  Future<bool> _checkBlockStatus() async {
  bool isBlockedByMe = await blockService.isBlockedByMe(otherUid);
  bool isBlockedByOther = await blockService.amIBlockedByUser(otherUid);

  if (isBlockedByMe) {
    Get.snackbar("Blocked", "You blocked this user. Unblock to send messages.");
    return true;
  }

  if (isBlockedByOther) {
    Get.snackbar("Blocked", "This user has blocked you.");
    return true;
  }

  return false;
}
Future<void> clearChatForMe() async {
final chatId = _repo.getChatId(currentUid!, otherUid);

  final messagesRef = FirebaseFirestore.instance
      .collection('chats')
      .doc(chatId)
      .collection('messages');

  final snapshot = await messagesRef.get();

  final batch = FirebaseFirestore.instance.batch();

  for (var doc in snapshot.docs) {
    batch.delete(doc.reference); // ✅ delete ALL messages
  }

  await batch.commit();

  Get.snackbar("Success", "Chat cleared");
}



Future<void> checkBlockStatus() async {
  isBlockedByMe.value = await blockService.isBlockedByMe(otherUid);
  isBlockedByOther.value = await blockService.amIBlockedByUser(otherUid);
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
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> sendTextMessage() async {
    final text = inputController.text.trim();
    if (text.isEmpty) return;


    inputController.clear();
    if (await _checkBlockStatus()) return;

    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: FirebaseAuth.instance.currentUser!.uid,
      text: text,
      type: 'text',
      timestamp: DateTime.now(),
      isRead: false,
    );

    messages.add(optimistic);
    await Future.delayed(const Duration(milliseconds: 50));
    scrollToBottom();

    try {
      await _repo.sendText(otherUid, text);
    } catch (e) {
      Get.snackbar(easy.tr('Error'), easy.tr('Failed to send message:') + ' $e');
    }
  }

  Future<void> sendMediaMessage(XFile file, String mediaType) async {
    if (await _checkBlockStatus()) return;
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
      await Future.delayed(const Duration(milliseconds: 50));
      scrollToBottom();

      await _repo.sendText(otherUid, downloadUrl, type: mediaType);
      developer.log('Sent $mediaType message with URL: $downloadUrl', name: 'ChatController');
    } catch (e) {
      Get.snackbar(easy.tr('Error'), easy.tr('Failed to send media:') + ' $e');
      developer.log('Error sending media: $e', name: 'ChatController');
    }
  }

  Future<void> sendIconMessage(String iconIdentifier) async {
    // if (await _checkBlockStatus()) return;
    try {
      final optimistic = MessageModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}_${iconIdentifier.hashCode}',
        senderId: currentUid!,
        text: iconIdentifier,
        type: 'icon',
        iconIdentifier: iconIdentifier,
        timestamp: DateTime.now(),
        isRead: false,
      );

      messages.add(optimistic);
      await Future.delayed(const Duration(milliseconds: 50));
      scrollToBottom();

      await _repo.sendText(otherUid, iconIdentifier, type: 'icon');
      developer.log('Icon sent: $iconIdentifier', name: 'ChatController');
    } catch (e) {
      Get.snackbar(easy.tr('Error'), easy.tr('Failed to send icon:') + ' $e');
      developer.log('Error sending icon: $e', name: 'ChatController');
    }
  }

  Future<void> sendSelectedIconOnEnter(String? iconIdentifier) async {
    // if (await _checkBlockStatus()) return;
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
      await Future.delayed(const Duration(milliseconds: 50));
      scrollToBottom();

      await _repo.sendText(otherUid, iconIdentifier, type: 'icon');
      developer.log('Icon sent via Enter: $iconIdentifier', name: 'ChatController');
    } catch (e) {
      Get.snackbar(easy.tr('Error'), easy.tr('Failed to send icon via Enter:') + ' $e');
      developer.log('Error sending icon via Enter: $e', name: 'ChatController');
    }
  }

  Future<void> sendMultipleIcons(List<String> iconIdentifiers) async {
    // if (await _checkBlockStatus()) return;
    try {
      if (iconIdentifiers.isEmpty) return;

      final combinedIdentifier = iconIdentifiers.join(',');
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
      await Future.delayed(const Duration(milliseconds: 50));
      scrollToBottom();

      await _repo.sendText(otherUid, combinedIdentifier, type: 'icon');
      developer.log('Multiple icons sent: $combinedIdentifier', name: 'ChatController');
    } catch (e) {
      Get.snackbar(easy.tr('Error'), easy.tr('Failed to send multiple icons:') + ' $e');
      developer.log('Error sending multiple icons: $e', name: 'ChatController');
    }
  }

  @override
  void onClose() {
    _messagesSub?.cancel();
    _otherUserSub?.cancel();
    inputController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
