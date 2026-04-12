import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BlockService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  Future<void> blockUser(String targetUserId) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blockedUsers')
        .doc(targetUserId)
        .set({
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblockUser(String targetUserId) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blockedUsers')
        .doc(targetUserId)
        .delete();
  }

  Future<bool> isBlockedByMe(String targetUserId) async {
    final doc = await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blockedUsers')
        .doc(targetUserId)
        .get();

    return doc.exists;
  }

  Future<bool> amIBlockedByUser(String targetUserId) async {
    final doc = await _firestore
        .collection('users')
        .doc(targetUserId)
        .collection('blockedUsers')
        .doc(currentUserId)
        .get();

    return doc.exists;
  }
}