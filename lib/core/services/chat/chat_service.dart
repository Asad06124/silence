// lib/core/services/chat/chat_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String getChatId(String a, String b) {
    final list = [a, b]..sort();
    return list.join('_');
  }

  Future<void> ensureChatExists(String chatId, List<String> participants) async {
    final ref = _firestore.collection('chats').doc(chatId);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'participants': participants,
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'typing': {},
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// 🔹 Stream for chat messages (latest first)
  Stream<List<MessageModel>> messagesStream(String chatId, {int limit = 50}) {
    final q = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(limit);
    return q.snapshots().map(
      (snap) => snap.docs.map((d) => MessageModel.fromDoc(d)).toList(),
    );
  }

  /// 🔹 Stream of chats for inbox view
  Stream<List<ChatModel>> inboxStream(String uid) {
    final q = _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true);

    return q.snapshots().map(
      (snap) => snap.docs.map((d) => ChatModel.fromDoc(d)).toList(),
    );
  }

  /// 🔹 Send a message
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required List<String> participants,
  }) async {
    final batch = _firestore.batch();
    final chatRef = _firestore.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    batch.set(msgRef, {
      'senderId': message.senderId,
      'text': message.text,
      'type': message.type,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'isRead': false,
    });

    batch.set(chatRef, {
      'participants': participants,
      'lastMessage': message.type == 'text' ? message.text : '[Media]',
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  /// 🔹 Mark unread messages as read
  Future<void> markMessagesRead(String chatId, String readerId) async {
    final q = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in q.docs) {
      if (doc.data()['senderId'] == readerId) continue;
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// 🔹 Stream user profile (for online/presence)
  Stream<AppUser> userStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((d) => AppUser.fromDoc(d));
  }

  /// 🔹 Typing indicator update
  Future<void> setTyping(String chatId, String uid, bool isTyping) async {
    await _firestore.collection('chats').doc(chatId).set({
      'typing': {uid: isTyping}
    }, SetOptions(merge: true));
  }
}
