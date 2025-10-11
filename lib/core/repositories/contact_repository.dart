// lib/core/repositories/contact_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/services/chat/contacts_service.dart';
import 'package:silence/core/services/chat/firestore_user_service.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class ContactRepository {
  final ContactsService _deviceService = ContactsService();
  final FirestoreUserService _userService = FirestoreUserService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _box = GetStorage();

  Future<Map<String, List<ContactModel>>> getContactsSplit() async {
    final deviceContacts = await _deviceService.getDeviceContacts();
    final appUsers = await _userService.getRegisteredUsers();

    final appNumbers = appUsers.map((u) => u.phoneNumber.replaceAll(' ', '')).toSet();

    final registered = deviceContacts
        .where((c) => appNumbers.contains(c.phoneNumber.replaceAll(' ', '')))
        .map((c) => c.copyWith(isRegistered: true))
        .toList();

    final unregistered = deviceContacts
        .where((c) => !appNumbers.contains(c.phoneNumber.replaceAll(' ', '')))
        .toList();

    return {
      'registered': registered,
      'unregistered': unregistered,
    };
  }

  /// ✅ Create or get existing chat room between current user and contact
  Future<Map<String, dynamic>?> createOrGetChatRoom(String contactPhone) async {
    try {
      final currentUserId = _box.read('userId'); // stored in login or profile
      if (currentUserId == null) throw Exception('User not logged in');

      // 🟢 Fetch contact user record from Firestore
      final userDoc = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: contactPhone)
          .limit(1)
          .get();

      if (userDoc.docs.isEmpty) {
        throw Exception('User not found in app');
      }

      final contactId = userDoc.docs.first.id;

      // 🟢 Check for existing 1-1 chat room
      final existing = await _firestore
          .collection('chats')
          .where('isGroup', isEqualTo: false)
          .where('participants', arrayContains: currentUserId)
          .get();

      for (final doc in existing.docs) {
        final participants = List<String>.from(doc['participants'] ?? []);
        if (participants.contains(contactId)) {
          // ✅ Already exists
          return {'chatRoomId': doc.id, 'contactId': contactId};
        }
      }

      // 🆕 Create new chat room
      final newRoomRef = _firestore.collection('chats').doc();
      await newRoomRef.set({
        'id': newRoomRef.id,
        'isGroup': false,
        'participants': [currentUserId, contactId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageTime': null,
      });

      return {'chatRoomId': newRoomRef.id, 'contactId': contactId};
    } catch (e) {
      print('Error creating/fetching chat room: $e');
      return null;
    }
  }
}

extension CopyContact on ContactModel {
  ContactModel copyWith({
    String? name,
    String? phoneNumber,
    String? imageUrl,
    String? initials,
    bool? isRegistered,
  }) {
    return ContactModel(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      initials: initials ?? this.initials,
      isRegistered: isRegistered ?? this.isRegistered,
    );
  }
}
