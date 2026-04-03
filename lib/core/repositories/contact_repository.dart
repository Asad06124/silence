import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/services/chat/contacts_service.dart';
import 'package:silence/core/services/chat/firestore_user_service.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContactRepository {
  final ContactsService _deviceService = ContactsService();
  final FirestoreUserService _userService = FirestoreUserService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _box = GetStorage();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Logger _logger = Logger();

  Future<String?> _normalizePhoneNumber(String phone, {String? regionCode}) async {
    String cleaned = phone.replaceAll(RegExp(r'[\s()-]'), '');
    final countryPrefixes = {
      'PK': '+92',
      'US': '+1',
      'IL': '+972',
    };
    if (!cleaned.startsWith('+')) {
      String? prefix;
      if (cleaned.startsWith('0')) {
        prefix = countryPrefixes[regionCode ?? 'PK'] ?? '+92';
        cleaned = '$prefix${cleaned.substring(1)}';
      } else {
        cleaned = '+$cleaned';
      }
    }
    final variants = <String>{cleaned};
    if (cleaned.startsWith('+92')) {
      variants.add('0${cleaned.substring(3)}');
    } else if (cleaned.startsWith('+1')) {
      variants.add(cleaned.substring(2));
    } else if (cleaned.startsWith('+972')) {
      variants.add('0${cleaned.substring(4)}');
    }
    _logger.d('Normalized phone $phone to: $variants');
    return variants.first;
  }

  Future<List<String>> _getPhoneNumberVariants(String phone, {String? regionCode}) async {
    final variants = <String>{};
    String cleaned = phone.replaceAll(RegExp(r'[\s()-]'), '');
    variants.add(phone);
    variants.add(cleaned);
    final countryPrefixes = {
      'PK': '+92',
      'US': '+1',
      'IL': '+972',
    };
    if (cleaned.startsWith('+')) {
      variants.add(cleaned.substring(1));
      if (cleaned.startsWith('+92')) {
        variants.add('0${cleaned.substring(3)}');
        variants.add('+92 ${cleaned.substring(3)}');
      } else if (cleaned.startsWith('+1')) {
        variants.add(cleaned.substring(2));
      } else if (cleaned.startsWith('+972')) {
        variants.add('0${cleaned.substring(4)}');
      }
    } else if (cleaned.startsWith('0')) {
      String? prefix = countryPrefixes[regionCode ?? 'PK'] ?? '+92';
      variants.add('$prefix${cleaned.substring(1)}');
      variants.add('$prefix ${cleaned.substring(1)}');
    } else {
      variants.add('+$cleaned');
    }
    _logger.d('Phone variants for $phone: $variants');
    return variants.toList();
  }

  Future<Map<String, List<ContactModel>>> getContactsSplit() async {
    try {
      _logger.i('Fetching registered users from Firestore');
      final appUsers = await _userService.getRegisteredUsers();
      _logger.i('Found ${appUsers.length} registered users');

      final appNumbers = <String, ContactModel>{};
      for (var user in appUsers) {
        final variants = await _getPhoneNumberVariants(user.phoneNumber);
        for (var variant in variants) {
          appNumbers[variant] = user;
        }
      }
      _logger.d('Normalized registered phone numbers: ${appNumbers.keys.toList()}');

      _logger.i('Fetching device contacts');
      final deviceContacts = await _deviceService.getDeviceContacts();
      _logger.i('Fetched ${deviceContacts.length} device contacts');

      final currentUserPhoneVariants = _auth.currentUser?.phoneNumber != null
          ? await _getPhoneNumberVariants(_auth.currentUser!.phoneNumber!)
          : <String>[];
      _logger.d('Current user phone variants: $currentUserPhoneVariants');

      final registered = <ContactModel>[];
      final unregistered = <ContactModel>[];

      for (var contact in deviceContacts) {
        final variants = await _getPhoneNumberVariants(contact.phoneNumber);
        bool isCurrentUser = false;
        for (var variant in variants) {
          if (currentUserPhoneVariants.contains(variant)) {
            isCurrentUser = true;
            _logger.d('Skipping current user contact: ${contact.name}, phone: ${contact.phoneNumber}');
            break;
          }
        }
        if (isCurrentUser) continue;

        bool isRegistered = false;
        for (var variant in variants) {
          if (appNumbers.containsKey(variant)) {
            final user = appNumbers[variant]!;
            _logger.d('Matched contact: ${contact.name}, phone: ${contact.phoneNumber}, variant: $variant');
            registered.add(contact.copyWith(
              isRegistered: true,
              name: user.name,
              imageUrl: user.imageUrl,
            ));
            isRegistered = true;
            break;
          }
        }
        if (!isRegistered) {
          _logger.d('Unregistered contact: ${contact.name}, phone: ${contact.phoneNumber}');
          unregistered.add(contact);
        }
      }

      _logger.i('Registered contacts: ${registered.length}, Unregistered contacts: ${unregistered.length}');
      return {
        'registered': registered,
        'unregistered': unregistered,
      };
    } catch (e) {
      _logger.e('Error fetching contacts: $e');
      return {'registered': [], 'unregistered': []};
    }
  }

  Future<Map<String, dynamic>?> createOrGetChatRoom(String contactPhone) async {
    try {
      final currentUserId = _box.read('userId');
      if (currentUserId == null) {
        _logger.e('User not logged in');
        throw Exception('User not logged in');
      }
      _logger.d('Current user ID: $currentUserId');

      final variants = await _getPhoneNumberVariants(contactPhone);
      if (variants.isEmpty) {
        _logger.w('Invalid phone number: $contactPhone');
        throw Exception('Invalid phone number');
      }
      _logger.d('Querying Firestore for user with phone variants: $variants');

      String? contactId;
      for (var phone in variants) {
        final userDoc = await _firestore
            .collection('users')
            .where('phoneNumber', isEqualTo: phone)
            .limit(1)
            .get();
        if (userDoc.docs.isNotEmpty) {
          contactId = userDoc.docs.first.id;
          _logger.d('Found contact ID: $contactId for phone: $phone');
          break;
        }
      }

      if (contactId == null) {
        _logger.w('User not found for phone variants: $variants');
        throw Exception('User not found in app');
      }

      _logger.d('Checking for existing chat with participants: $currentUserId, $contactId');
      final existing = await _firestore
          .collection('chats')
          .where('isGroup', isEqualTo: false)
          .where('participants', arrayContains: currentUserId)
          .get();

      for (final doc in existing.docs) {
        final participants = List<String>.from(doc['participants'] ?? []);
        if (participants.contains(contactId)) {
          _logger.i('Found existing chat room: ${doc.id}');
          return {'chatRoomId': doc.id, 'contactId': contactId};
        }
      }

      _logger.i('Creating new chat room for $currentUserId and $contactId');
      final newRoomRef = _firestore.collection('chats').doc();
      await newRoomRef.set({
        'id': newRoomRef.id,
        'isGroup': false,
        'participants': [currentUserId, contactId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageTime': null,
      });

      _logger.i('Created new chat room: ${newRoomRef.id}');
      return {'chatRoomId': newRoomRef.id, 'contactId': contactId};
    } catch (e) {
      _logger.e('Error creating/fetching chat room: $e');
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