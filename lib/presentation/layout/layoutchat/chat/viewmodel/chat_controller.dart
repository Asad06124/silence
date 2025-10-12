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
  final String otherUid;

  ChatController({required this.otherUid});

  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rxn<AppUser> otherUser = Rxn<AppUser>();

  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  StreamSubscription<List<MessageModel>>? _messagesSub;
  StreamSubscription<AppUser>? _otherUserSub;

  @override
  void onInit() {
    super.onInit();
    _initStreams();
    // Immediately mark read on init (safe if no unread, and handles empty chats)
    _repo.markRead(otherUid);
  }

  Future<void> _initStreams() async {
    if (otherUid.isEmpty) {
      Get.snackbar('Error', 'Invalid chat: user ID is empty');
      return;
    }

    await _repo.ensureChatWith(otherUid);

    await _messagesSub?.cancel();
    await _otherUserSub?.cancel();

    _messagesSub = _repo.messagesStream(otherUid).listen((list) async {
      messages.assignAll(list);

      // Mark read again if new messages arrive while chat is open
      if (list.isNotEmpty) {
        await _repo.markRead(otherUid);
      }

      // Auto-scroll to bottom
      await Future.delayed(const Duration(milliseconds: 100));
      scrollToBottom();
    });

    _otherUserSub = _repo.otherUserStream(otherUid).listen((u) {
      otherUser.value = u;
    });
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

  @override
  void onClose() {
    _messagesSub?.cancel();
    _otherUserSub?.cancel();
    inputController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}