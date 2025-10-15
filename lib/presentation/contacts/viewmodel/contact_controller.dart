import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/core/repositories/contact_repository.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class ContactsController extends GetxController {
  final ContactRepository _repo = ContactRepository();
  final ChatRepository _chatRepository = ChatRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _box = GetStorage();
  final Logger _logger = Logger();

  final RxList<ContactModel> contacts = <ContactModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  static const _kCachedRegistered = 'cached_contacts_registered';
  static const _kCachedAt = 'cached_contacts_at';

  @override
  void onInit() {
    super.onInit();
    _logger.i('ContactsController initialized');
    _loadCached();

    debounce(
      searchQuery,
      (_) => contacts.refresh(),
      time: const Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadContacts();
    });
  }

  void _loadCached() {
    try {
      final raw = _box.read(_kCachedRegistered);
      if (raw != null && raw is String && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw) as List;
        final list = decoded
            .map((e) => ContactModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        contacts.assignAll(list);
        _logger.i('Loaded ${list.length} cached contacts');
      }
    } catch (e) {
      _logger.e('Error loading cached contacts: $e');
    }
  }

  Future<void> _saveCache(List<ContactModel> list) async {
    try {
      final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
      await _box.write(_kCachedRegistered, encoded);
      await _box.write(_kCachedAt, DateTime.now().toIso8601String());
      _logger.i('Saved ${list.length} contacts to cache');
    } catch (e) {
      _logger.e('Error saving contacts to cache: $e');
    }
  }

  Future<void> importContacts() async {
    try {
      isLoading.value = true;
      _logger.i('Importing contacts');
      await loadContacts();
      Get.snackbar(
        'Contacts Imported',
        'Your contacts have been refreshed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _logger.e('Error importing contacts: $e');
      Get.snackbar(
        'Error',
        'Failed to import contacts: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadContacts() async {
    try {
      isLoading.value = true;
      _logger.i('Loading contacts from repository');
      final data = await _repo.getContactsSplit();
      final registered = data['registered'] ?? <ContactModel>[];
      contacts.assignAll(registered);
      await _saveCache(registered);
      _logger.i('Loaded ${registered.length} registered contacts');
    } catch (e) {
      _logger.e('Error loading contacts: $e');
      Get.snackbar(
        'Error',
        'Failed to load contacts: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  List<ContactModel> get filteredContacts {
    if (searchQuery.value.trim().isEmpty) return contacts;
    final q = searchQuery.value.trim().toLowerCase();
    return contacts.where((c) {
      final name = c.name.toLowerCase();
      final phone = c.phoneNumber;
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  Future<List<String>> _getPhoneNumberVariants(String phone) async {
    final variants = <String>{};
    String cleaned = phone.replaceAll(RegExp(r'[\s()-]'), '');
    
    // Add raw and cleaned versions
    variants.add(phone);
    variants.add(cleaned);
    
    // Handle country-specific formats
    final countryPrefixes = {
      'PK': '+92',
      'US': '+1',
      'IL': '+972',
    };
    
    if (cleaned.startsWith('+')) {
      variants.add(cleaned.substring(1)); // e.g., 923200098711
      if (cleaned.startsWith('+92')) {
        variants.add('0${cleaned.substring(3)}'); // e.g., 03200098711
        variants.add('+92 ${cleaned.substring(3)}'); // e.g., +92 3200098711
      } else if (cleaned.startsWith('+1')) {
        variants.add(cleaned.substring(2)); // e.g., 2025550123
      } else if (cleaned.startsWith('+972')) {
        variants.add('0${cleaned.substring(4)}'); // e.g., 0541234567
      }
    } else if (cleaned.startsWith('0')) {
      // Assume Pakistan by default, adjust based on context if needed
      variants.add('+92${cleaned.substring(1)}'); // e.g., +923200098711
      variants.add('+92 ${cleaned.substring(1)}'); // e.g., +92 3200098711
    } else {
      variants.add('+$cleaned'); // Fallback
    }
    
    _logger.d('Phone variants for $phone: $variants');
    return variants.toList();
  }

  

  Future<void> startChat(ContactModel contact) async {
    try {
      isLoading.value = true;
      _logger.i('Starting chat with contact: ${contact.name} (${contact.phoneNumber})');

      final userId = _auth.currentUser?.uid ?? _box.read('userId');
      if (userId == null) {
        _logger.e('Current user ID is null, cannot start chat');
        Get.snackbar('Error', 'User not logged in', snackPosition: SnackPosition.BOTTOM);
        return;
      }
      _logger.d('Current user ID: $userId');

      // Get phone number variants
      final phoneVariants = await _getPhoneNumberVariants(contact.phoneNumber);
      _logger.d('Phone number variants: $phoneVariants');

      // Fetch all users to debug phone numbers
      final allUsers = await _firestore.collection('users').get();
      _logger.d('All users phone numbers: ${allUsers.docs.map((doc) => doc.data()['phoneNumber']).toList()}');

      // Try to find user by phone number variants
      String? otherUserId;
      Map<String, dynamic>? userData;
      for (var phone in phoneVariants) {
        _logger.d('Querying Firestore for user with phoneNumber: $phone');
        final userQuery = await _firestore
            .collection('users')
            .where('phoneNumber', isEqualTo: phone)
            .limit(1)
            .get();

        if (userQuery.docs.isNotEmpty) {
          otherUserId = userQuery.docs.first.id;
          userData = userQuery.docs.first.data();
          _logger.d('Found user by phone: $otherUserId, data: $userData');
          break;
        }
      }

      // Fallback to searching by name
      if (otherUserId == null) {
        _logger.d('No user found by phone, trying by name: ${contact.name}');
        final userQuery = await _firestore.collection('users').get();
        final users = userQuery.docs.where((doc) {
          final name = doc.data()['name']?.toString().toLowerCase() ?? '';
          return name.contains(contact.name.toLowerCase());
        }).toList();

        if (users.isNotEmpty) {
          otherUserId = users.first.id;
          userData = users.first.data();
          _logger.d('Found user by name: $otherUserId, data: $userData');
        } else {
          _logger.w('No user found with phoneNumber: $phoneVariants or name: ${contact.name}');
          Get.snackbar('Error', 'User not found in app', snackPosition: SnackPosition.BOTTOM);
          return;
        }
      }

      // Check for existing chat
      _logger.d('Checking for existing chat with users: $userId, $otherUserId');
      final chatQuery = await _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .get();

      String? chatRoomId;
      for (var doc in chatQuery.docs) {
        final participants = List<String>.from(doc.data()['participants'] ?? []);
        if (participants.contains(otherUserId)) {
          chatRoomId = doc.id;
          _logger.d('Found existing chat room: $chatRoomId, participants: $participants');
          break;
        }
      }

      if (chatRoomId != null) {
        // Navigate to existing chat
        _logger.i('Navigating to existing chat room: $chatRoomId');
        Get.toNamed('/chatscreen', arguments: {
          'otherUid': otherUserId,
          'name': userData!['name'] ?? contact.name,
          'avatarPath': userData!['profileImage'] ?? contact.imageUrl,
        });
      } else {
        _logger.w('No existing chat found, attempting to create new chat');
        try {
          await _chatRepository.ensureChatWith(otherUserId!);
          // Query again to get the new chat room ID
          final newChatQuery = await _firestore
              .collection('chats')
              .where('participants', arrayContains: userId)
              .get();

          for (var doc in newChatQuery.docs) {
            final participants = List<String>.from(doc.data()['participants'] ?? []);
            if (participants.contains(otherUserId)) {
              chatRoomId = doc.id;
              _logger.d('New chat room created: $chatRoomId, participants: $participants');
              break;
            }
          }

          if (chatRoomId != null) {
            _logger.i('Navigating to new chat room: $chatRoomId');
            Get.toNamed('/chatscreen', arguments: {
              'otherUid': otherUserId,
              'name': userData!['name'] ?? contact.name,
              'avatarPath': userData!['profileImage'] ?? contact.imageUrl,
            });
          } else {
            _logger.w('Failed to find new chat room for user: ${contact.phoneNumber}');
            Get.snackbar('Error', 'Failed to create chat', snackPosition: SnackPosition.BOTTOM);
          }
        } catch (e) {
          _logger.e('Error creating chat with ensureChatWith: $e');
          Get.snackbar('Error', 'Failed to create chat: $e', snackPosition: SnackPosition.BOTTOM);
        }
      }
    } catch (e) {
      _logger.e('Error starting chat: $e');
      Get.snackbar('Error', 'Failed to start chat: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}