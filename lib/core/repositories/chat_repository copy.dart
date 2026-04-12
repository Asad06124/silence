import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:silence/presentation/layout/layoutchat/model/message_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/chat_model.dart';

class ChatRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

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
        'participants': [currentUid, otherUid],
        'unread': {currentUid: 0, otherUid: 0},
        'createdAt': FieldValue.serverTimestamp(),
        'lastTimestamp': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastSender': '',
        'archivedBy': [],
      });
      print(
        '   - [Chat Creation] Created chat $chatId for users $currentUid and $otherUid',
      );
    }
  }
 String getChatId(String uid, String otherUid) {
    final ids = [uid, otherUid]..sort();
    return ids.join('_');
  }

  Stream<List<MessageModel>> messagesStream(String otherUid) {
    final chatId = _chatId(otherUid);
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) {
          print(
            '   - [Messages Stream] Fetched ${snap.docs.length} messages for chat $chatId',
          );
          return snap.docs.map((doc) => MessageModel.fromDoc(doc)).toList();
        });
  }

  Stream<AppUser> otherUserStream(String otherUid) {
    return _db.collection('users').doc(otherUid).snapshots().map((doc) {
      print(
        '   - [User Stream] Fetched user data for $otherUid: ${doc.data()}',
      );
      return AppUser.fromDoc(doc);
    });
  }

  Future<void> sendText(
    String otherUid,
    String text, {
    String type = 'text',
  }) async {
    final chatId = _chatId(otherUid);
    final msgRef = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();

    await msgRef.set({
      'senderId': currentUid,
      'text': text,
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 👇 Determine a user-friendly preview for the inbox
    String lastMessage;
    if (type == 'icon') {
      lastMessage = 'Sign message';
    } else if (type == 'image') {
      lastMessage = '📷 Photo';
    } else if (type == 'video') {
      lastMessage = '🎥 Video';
    } else if (type == 'audio') {
      lastMessage = '🎧 Audio';
    } else if (type == 'file') {
      lastMessage = '📄 File';
    } else {
      lastMessage = text;
    }

    // 👇 Save metadata including message type
    await _db.collection('chats').doc(chatId).set({
      'lastMessage': lastMessage,
      'lastMessageType': type,
      'lastSender': currentUid,
      'lastTimestamp': FieldValue.serverTimestamp(),
      'unread': {currentUid: 0, otherUid: FieldValue.increment(1)},
    }, SetOptions(merge: true));

    print(
      '   - [Send Text] Sent $type message to $chatId, Updated unread for $otherUid',
    );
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
      'unread.$currentUid': 0,
    });

    await batch.commit();
    print(
      '   - [Mark Read] Marked ${unreadQuery.docs.length} messages as read for chat $chatId',
    );
  }

  Stream<List<ChatModel>> inboxStream() {
    return _db
        .collection('chats')
        .where('participants', arrayContains: currentUid)
        .orderBy('lastTimestamp', descending: true)
        .snapshots()
        .map((snap) {
          final filteredDocs = snap.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final archivedBy = List<String>.from(data['archivedBy'] ?? []);
            return !archivedBy.contains(currentUid);
          }).toList();
          print(
            '   - [Inbox Stream] Fetched ${snap.docs.length} chats, filtered to ${filteredDocs.length} for $currentUid',
          );
          return filteredDocs.map((doc) => ChatModel.fromDoc(doc)).toList();
        });
  }

  Stream<List<ChatModel>> archiveStream() {
    return _db
        .collection('chats')
        .where('participants', arrayContains: currentUid)
        .orderBy('lastTimestamp', descending: true)
        .snapshots()
        .map((snap) {
          final filteredDocs = snap.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final archivedBy = List<String>.from(data['archivedBy'] ?? []);
            return archivedBy.contains(currentUid);
          }).toList();
          print(
            '   - [Archive Stream] Fetched ${snap.docs.length} chats, filtered to ${filteredDocs.length} archived for $currentUid',
          );
          return filteredDocs.map((doc) => ChatModel.fromDoc(doc)).toList();
        });
  }

  Future<void> archiveChat(String otherUid) async {
    final chatId = _chatId(otherUid);
    await _db.collection('chats').doc(chatId).update({
      'archivedBy': FieldValue.arrayUnion([currentUid]),
    });
    print('   - [Archive Chat] Archived chat $chatId for user $currentUid');
  }

  Future<void> unarchiveChat(String otherUid) async {
    final chatId = _chatId(otherUid);
    await _db.collection('chats').doc(chatId).update({
      'archivedBy': FieldValue.arrayRemove([currentUid]),
    });
    print('   - [Unarchive Chat] Unarchived chat $chatId for user $currentUid');
  }
}
