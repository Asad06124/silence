import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';

class ChatRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get currentUid => _auth.currentUser!.uid;

  String _chatId(String otherUid) {
    final ids = [currentUid, otherUid]..sort();
    return ids.join('_');
  }

  Future<void> ensureChatWith(String otherUid) async {
    final chatId = _chatId(otherUid);
    final chatRef = _db.collection('chats').doc(chatId);
    final snapshot = await chatRef.get();
    if (!snapshot.exists) {
      await chatRef.set({
        'participants': [currentUid, otherUid],  // Standardized to 'participants'
        'unread': {currentUid: 0, otherUid: 0},  // Initialize unread counts
        'createdAt': FieldValue.serverTimestamp(),
        'lastTimestamp': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastSender': '',
      });
    }
  }

  Stream<List<MessageModel>> messagesStream(String otherUid) {
    final chatId = _chatId(otherUid);
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => MessageModel.fromDoc(doc)).toList());
  }

  Stream<AppUser> otherUserStream(String otherUid) {
    return _db.collection('users').doc(otherUid).snapshots().map(
          (doc) => AppUser.fromDoc(doc),
        );
  }

  Future<void> sendText(String otherUid, String text) async {
    final chatId = _chatId(otherUid);
    final msgRef = _db.collection('chats').doc(chatId).collection('messages').doc();

    await msgRef.set({
      'senderId': currentUid,
      'text': text,
      'type': 'text',
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    await _db.collection('chats').doc(chatId).set({
      'lastMessage': text,
      'lastSender': currentUid,
      'lastTimestamp': FieldValue.serverTimestamp(),
      'unread.$otherUid': FieldValue.increment(1),  // Increment recipient's unread
    }, SetOptions(merge: true));
  }

  Future<void> markRead(String otherUid) async {
    final chatId = _chatId(otherUid);
    final unreadQuery = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('senderId', isEqualTo: otherUid)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (var doc in unreadQuery.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    batch.update(_db.collection('chats').doc(chatId), {
      'unread.$currentUid': 0,  // Reset current user's unread
    });

    await batch.commit();
  }

  Stream<List<ChatModel>> inboxStream() {
    return _db
        .collection('chats')
        .where('participants', arrayContains: currentUid)  // Standardized to 'participants'
        .orderBy('lastTimestamp', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => ChatModel.fromDoc(doc)).toList());
  }
}