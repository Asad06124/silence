// lib/presentation/inbox/viewmodel/inbox_controller.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';

class InboxController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  ChatRepository get repo => _repo;
  final RxList<ChatModel> chats = <ChatModel>[].obs;
  final RxMap<String, AppUser> userProfiles = <String, AppUser>{}.obs;
  final RxBool isLoading = true.obs;

  StreamSubscription<List<ChatModel>>? _inboxSub;

  @override
  void onInit() {
    super.onInit();
    _listenInbox();
  }

  void _listenInbox() {
    _inboxSub = _repo.inboxStream().listen((list) {
      chats.assignAll(list);
      for (var chat in list) {
        // Get the other user’s ID
        final otherId = chat.participants.firstWhere(
          (id) => id != _repo.currentUid,
          orElse: () => '',
        );
        if (otherId.isNotEmpty && !userProfiles.containsKey(otherId)) {
          _repo.otherUserStream(otherId).listen((user) {
            userProfiles[otherId] = user;
          });
        }
      }
      isLoading.value = false;
    });
  }

  @override
  void onClose() {
    _inboxSub?.cancel();
    super.onClose();
  }
}
