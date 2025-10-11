// lib/presentation/chat/viewmodel/chat_controller.dart

import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';

class ChatController extends GetxController {
  final ChatRepository _repo = ChatRepository();

  String get currentUid => _repo.currentUid;

  final String otherUid; // Passed from Get.toNamed or Get.arguments

  ChatController({required this.otherUid});

  // UI reactive variables
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rxn<AppUser> otherUser = Rxn<AppUser>();

  final TextEditingController inputController = TextEditingController();

  // Stream subscriptions (instead of late final streams)
  StreamSubscription<List<MessageModel>>? _messagesSub;
  StreamSubscription<AppUser>? _otherUserSub;

  @override
  void onInit() {
    super.onInit();
    _initStreams();
  }

  Future<void> _initStreams() async {
    if (otherUid.isEmpty) {
      Get.snackbar('Error', 'Invalid chat: user ID is empty');
      return;
    }

    // Ensure chat document exists before subscribing
    await _repo.ensureChatWith(otherUid);

    // Cancel previous subs if re-init
    await _messagesSub?.cancel();
    await _otherUserSub?.cancel();

    // Listen to messages
    _messagesSub = _repo.messagesStream(otherUid).listen((list) {
      messages.assignAll(list.reversed.toList());
      _repo.markRead(otherUid);
    });

    // Listen to user data
    _otherUserSub = _repo.otherUserStream(otherUid).listen((u) {
      otherUser.value = u;
    });
  }

  Future<void> sendTextMessage() async {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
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

    try {
      await _repo.sendText(otherUid, text);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e');
    }
  }

  @override
  void onClose() {
    _messagesSub?.cancel();
    _otherUserSub?.cancel();
    inputController.dispose();
    super.onClose();
  }
}
