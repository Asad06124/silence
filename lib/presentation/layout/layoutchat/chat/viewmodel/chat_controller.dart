import 'dart:async';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'dart:developer' as developer;

class ChatController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  String get currentUid => _repo.currentUid;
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
    if (otherUid.isEmpty) {
      developer.log('Error: otherUid is empty', name: 'ChatController');
      Get.snackbar('Error', 'Invalid chat: user ID is empty');
      return;
    }
    _initStreams();
  }

  Future<void> _initStreams() async {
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
        // Set initial date to the most recent message
        currentDate.value = DateTime(
          list.first.timestamp.year,
          list.first.timestamp.month,
          list.first.timestamp.day,
        );
      }
      await Future.delayed(const Duration(milliseconds: 100));
      scrollToBottom();
    }, onError: (e) {
      developer.log('Messages stream error: $e', name: 'ChatController');
      Get.snackbar('Error', 'Failed to load messages: $e');
    });

    _otherUserSub = _repo.otherUserStream(otherUid).listen((u) {
      otherUser.value = u;
      developer.log('Fetched user data for $otherUid: ${u.toJson()}', name: 'ChatController');
    }, onError: (e) {
      developer.log('User stream error: $e', name: 'ChatController');
      Get.snackbar('Error', 'Failed to load user data: $e');
    });
  }

  void updateCurrentDate(int firstVisibleIndex) {
    if (messages.isEmpty || firstVisibleIndex < 0 || firstVisibleIndex >= messages.length) {
      developer.log('Invalid index for date update: $firstVisibleIndex', name: 'ChatController');
      return;
    }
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
      developer.log('Send text error: $e', name: 'ChatController');
    }
  }

  Future<void> sendMediaMessage(XFile file) async {
    try {
      // Determine file type
      final isImage = file.mimeType?.startsWith('image/') ?? file.path.endsWith('.jpg') || file.path.endsWith('.png');
      final type = isImage ? 'image' : 'video';
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${type}_${currentUid}';
      final storageRef = FirebaseStorage.instance.ref().child('chat_media/$otherUid/$fileName');

      // Upload file to Firebase Storage
      final uploadTask = await storageRef.putFile(File(file.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Create optimistic message
      final optimistic = MessageModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        senderId: currentUid,
        text: downloadUrl,
        type: type,
        timestamp: DateTime.now(),
        isRead: false,
      );

      messages.add(optimistic);
      scrollToBottom();

      // Send message via repository
      await _repo.sendText(otherUid, downloadUrl, type: type);
      developer.log('Sent $type message with URL: $downloadUrl', name: 'ChatController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send media: $e');
      developer.log('Error sending media: $e', name: 'ChatController');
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