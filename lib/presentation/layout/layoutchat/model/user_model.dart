// lib/presentation/layout/layoutchat/model/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String? profileImage;
  final bool isOnline;
  final DateTime? lastSeen;

  AppUser({
    required this.uid,
    required this.name,
    this.profileImage,
    this.isOnline = false,
    this.lastSeen,
  });

  /// Use this everywhere
  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUser(
      uid: doc.id,
      name: data['name'] ?? '',
      profileImage: data['profileImage'] as String?,
      isOnline: data['isOnline'] == true,
      lastSeen: data['lastSeen'] != null
          ? (data['lastSeen'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'profileImage': profileImage,
        'isOnline': isOnline,
        'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      };
}
