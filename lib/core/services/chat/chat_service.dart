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

  /// 🔹 Ensure chat exists before sending or streaming messages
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
        'unread': {for (var id in participants) id: 0},
      });
    }
  }

  /// 🔹 Stream chat messages (latest first)
  Stream<List<MessageModel>> messagesStream(String chatId, {int limit = 50}) {
  final q = _firestore
      .collection('chats')
      .doc(chatId)
      .collection('messages')
      .orderBy('timestamp', descending: true)
      .limit(limit);

  return q.snapshots().map(
    (snap) => snap.docs.map((d) => MessageModel.fromDoc(d)).toList(), // ✅ fixed
  );
}


  /// 🔹 Stream list of chats for inbox view
  Stream<List<ChatModel>> inboxStream(String uid) {
    final q = _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true);

    return q.snapshots().map(
      (snap) => snap.docs.map((d) => ChatModel.fromDoc(d)).toList(),
    );
  }

  /// 🔹 Send a message + update unread count
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required List<String> participants,
  }) async {
    final batch = _firestore.batch();
    final chatRef = _firestore.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    // Identify receiver
    final receiverId =
        participants.firstWhere((id) => id != message.senderId, orElse: () => '');

    // Add new message
    batch.set(msgRef, {
      'senderId': message.senderId,
      'text': message.text,
      'type': message.type,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'isRead': false,
    });

    // Update chat info + unread counter
    batch.set(
      chatRef,
      {
        'participants': participants,
        'lastMessage': message.type == 'text' ? message.text : '[Media]',
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
        'unread.$receiverId': FieldValue.increment(1),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  /// 🔹 Mark messages as read + reset unread count
  Future<void> markMessagesRead(String chatId, String readerId) async {
    final chatRef = _firestore.collection('chats').doc(chatId);
    final unreadMessages = await chatRef
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in unreadMessages.docs) {
      if (doc.data()['senderId'] == readerId) continue;
      batch.update(doc.reference, {'isRead': true});
    }

    // Reset unread counter for this user
    batch.set(chatRef, {'unread.$readerId': 0}, SetOptions(merge: true));
    await batch.commit();
  }

  /// 🔹 Stream user profile (for online status or presence)
 Stream<AppUser> userStream(String uid) {
  return _firestore
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => AppUser.fromDoc(doc)); // ✅ fixed
}


  /// 🔹 Typing indicator update
  Future<void> setTyping(String chatId, String uid, bool isTyping) async {
    await _firestore.collection('chats').doc(chatId).set({
      'typing': {uid: isTyping}
    }, SetOptions(merge: true));
  }
}
