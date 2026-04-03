
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StatusService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> uploadStatusMedia(File file, String mediaType) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final ref = _storage
        .ref()
        .child('statuses')
        .child(user.uid)
        .child('${DateTime.now().millisecondsSinceEpoch}.$mediaType');

    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> createStatusDocument({
    required String mediaUrl,
    required String mediaType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data() ?? {};
    final userName = userData['name'] ?? user.displayName ?? 'User';
    final userAvatar = userData['profileImage'] ?? user.photoURL ?? '';

    final docRef = _firestore.collection('statuses').doc();

    await docRef.set({
      'id': docRef.id,
      'userId': user.uid,
      'userName': userName,
      'profileImage': userAvatar,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'createdAt': FieldValue.serverTimestamp(),
      'viewedBy': [],
      'likes': [],
    });
  }

  Future<void> uploadStatus(File file, String mediaType) async {
    final url = await uploadStatusMedia(file, mediaType);
    await createStatusDocument(mediaUrl: url, mediaType: mediaType);
  }
}