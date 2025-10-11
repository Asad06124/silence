import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:silence/core/repositories/contact_repository.dart';
import 'package:silence/core/services/chat/chat_service.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';
import 'package:silence/presentation/layout/layoutchat/model/user_model.dart';

class ContactsController extends GetxController {
  final ContactRepository _repo = ContactRepository();
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GetStorage _box = GetStorage();

  final RxList<ContactModel> contacts = <ContactModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  static const _kCachedRegistered = 'cached_contacts_registered';
  static const _kCachedAt = 'cached_contacts_at';

  @override
  void onInit() {
    super.onInit();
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
      }
    } catch (_) {
      // ignore cache errors
    }
  }

  Future<void> _saveCache(List<ContactModel> list) async {
    try {
      final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
      await _box.write(_kCachedRegistered, encoded);
      await _box.write(_kCachedAt, DateTime.now().toIso8601String());
    } catch (_) {}
  }

  Future<void> importContacts() async {
    try {
      isLoading.value = true;
      await loadContacts();
      Get.snackbar(
        'Contacts Imported',
        'Your contacts have been refreshed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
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
      final data = await _repo.getContactsSplit();
      final registered = data['registered'] ?? <ContactModel>[];
      contacts.assignAll(registered);
      await _saveCache(registered);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load contacts: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Filtered contacts for UI
  List<ContactModel> get filteredContacts {
    if (searchQuery.value.trim().isEmpty) return contacts;
    final q = searchQuery.value.trim().toLowerCase();
    return contacts.where((c) {
      final name = c.name.toLowerCase();
      final phone = c.phoneNumber;
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  /// ✅ Start chat safely
  Future<void> startChat(ContactModel contact) async {
    try {
      isLoading.value = true;

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        Get.snackbar('Error', 'No logged-in user found.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final currentUid = currentUser.uid;
      final otherUid = await _getUserIdByPhone(contact.phoneNumber);

      if (otherUid == null || otherUid.isEmpty) {
        Get.snackbar('Error', 'User not found in app.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Deterministic chatId
      final chatId = _chatService.getChatId(currentUid, otherUid);
      if (chatId.isEmpty) {
        Get.snackbar('Error', 'Failed to create chat ID.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // ✅ Ensure chat exists
      await _chatService.ensureChatExists(chatId, [currentUid, otherUid]);

      // 🔍 Debugging log (optional)
      debugPrint("✅ Starting chat: chatId=$chatId, users=[$currentUid, $otherUid]");

      // ✅ Navigate to Chat Screen with proper arguments
      Get.toNamed(
        '/chatscreen',
        arguments: {
          'chatId': chatId,
          'contact': contact,
          'participants': [currentUid, otherUid],
        },
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to start chat: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Helper to fetch Firestore user ID by phone number
  Future<String?> _getUserIdByPhone(String phone) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('phoneNumber', isEqualTo: phone)
          .limit(1)
          .get();
      if (query.docs.isEmpty) return null;
      return query.docs.first.id;
    } catch (e) {
      debugPrint("🔥 Error getting user by phone: $e");
      return null;
    }
  }
}
