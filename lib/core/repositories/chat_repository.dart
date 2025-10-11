// lib/core/repositories/chat_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:silence/core/services/chat/chat_service.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';

class ChatRepository {
  final ChatService _service = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUid => _auth.currentUser!.uid;

  String getChatIdFor(String otherUid) {
    final ids = [currentUid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<void> ensureChatWith(String otherUid) async {
    final chatId = getChatIdFor(otherUid);
    await _service.ensureChatExists(chatId, [currentUid, otherUid]);
  }

  Stream<List<MessageModel>> messagesStream(String otherUid, {int limit = 50}) {
    final chatId = getChatIdFor(otherUid);
    return _service.messagesStream(chatId, limit: limit);
  }

  Future<void> sendText(String otherUid, String text) async {
    final chatId = getChatIdFor(otherUid);
    await _service.ensureChatExists(chatId, [currentUid, otherUid]);

    final msg = MessageModel(
      id: '',
      senderId: currentUid,
      text: text,
      type: 'text',
      timestamp: DateTime.now(),
      isRead: false,
    );

    await _service.sendMessage(
      chatId: chatId,
      message: msg,
      participants: [currentUid, otherUid],
    );
  }

  Future<void> markRead(String otherUid) async {
    final chatId = getChatIdFor(otherUid);
    await _service.markMessagesRead(chatId, currentUid);
  }

  Stream<AppUser> otherUserStream(String otherUid) {
    return _service.userStream(otherUid);
  }

  /// 🔹 Inbox list stream for current user
  Stream<List<ChatModel>> inboxStream() {
    return _service.inboxStream(currentUid);
  }

  /// 🔹 Typing status helper
  Future<void> setTyping(String otherUid, bool isTyping) async {
    final chatId = getChatIdFor(otherUid);
    await _service.setTyping(chatId, currentUid, isTyping);
  }
}
