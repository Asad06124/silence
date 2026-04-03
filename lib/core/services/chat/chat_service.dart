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
        'unread': {for (var id in participants) id: 0},
      });
      print('   - [ChatService Creation] Created chat $chatId for $participants');
    }
  }

  Stream<List<MessageModel>> messagesStream(String chatId, {int limit = 50}) {
    final q = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(limit);

    return q.snapshots().map((snap) {
      print('   - [ChatService Messages] Fetched ${snap.docs.length} messages for $chatId');
      return snap.docs.map((d) => MessageModel.fromDoc(d)).toList();
    });
  }

  Stream<List<ChatModel>> inboxStream(String uid) {
    final q = _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true);

    return q.snapshots().map((snap) {
      print('   - [ChatService Inbox] Fetched ${snap.docs.length} chats for $uid');
      return snap.docs.map((d) => ChatModel.fromDoc(d)).toList();
    });
  }

  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
    required List<String> participants,
  }) async {
    final batch = _firestore.batch();
    final chatRef = _firestore.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    final receiverId =
        participants.firstWhere((id) => id != message.senderId, orElse: () => '');

    batch.set(msgRef, {
      'senderId': message.senderId,
      'text': message.text,
      'type': message.type,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'isRead': false,
    });

    batch.set(
      chatRef,
      {
        'participants': participants,
        'lastMessage': message.type == 'text' ? message.text : '[Media]',
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
        'unread': {
          for (var id in participants)
            id: id == message.senderId ? 0 : FieldValue.increment(1),
        },
      },
      SetOptions(merge: true),
    );

    await batch.commit();
    print('   - [ChatService Send] Sent message to $chatId, Updated unread for $receiverId');
  }

  Future<void> markMessagesRead(String chatId, String readerId) async {
    final chatRef = _firestore.collection('chats').doc(chatId);
    final unreadMessages = await chatRef
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: readerId)
        .get();

    final batch = _firestore.batch();
    for (final doc in unreadMessages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    batch.set(chatRef, {'unread.$readerId': 0}, SetOptions(merge: true));
    await batch.commit();
    print('   - [ChatService Mark Read] Marked ${unreadMessages.docs.length} messages as read for $readerId in chat $chatId');
  }

  Stream<AppUser> userStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      print('   - [ChatService User] Fetched user data for $uid: ${doc.data()}');
      return AppUser.fromDoc(doc);
    });
  }

  Future<void> setTyping(String chatId, String uid, bool isTyping) async {
    await _firestore.collection('chats').doc(chatId).set({
      'typing': {uid: isTyping}
    }, SetOptions(merge: true));
    print('   - [ChatService Typing] Set typing $isTyping for $uid in chat $chatId');
  }
}
