// lib/presentation/contacts/viewmodel/contact_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/repositories/contact_repository.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class ContactsController extends GetxController {
  final ContactRepository _repo = ContactRepository();
  final GetStorage _box = GetStorage();

  final RxList<ContactModel> contacts = <ContactModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  // caching keys
  static const _kCachedRegistered = 'cached_contacts_registered';
  static const _kCachedAt = 'cached_contacts_at';

  @override
  void onInit() {
    super.onInit();

    // show cached data immediately (if any)
    _loadCached();

    // debounce the search to avoid rebuild spikes
    debounce(searchQuery, (_) {
      // trigger UI updates by touching contacts (filtered getter handles)
      contacts.refresh();
    }, time: const Duration(milliseconds: 300));

    // load fresh from repo after first frame to keep UI snappy
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadContacts();
    });
  }

  void _loadCached() {
    try {
      final raw = _box.read(_kCachedRegistered);
      if (raw != null && raw is String && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw) as List;
        final list = decoded.map((e) => ContactModel.fromJson(Map<String, dynamic>.from(e))).toList();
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
      // If you use contacts_service or platform integration, call it here.
      // For now call loadContacts (which fetches fresh repo data).
      await loadContacts();
      Get.snackbar('Contacts Imported', 'Your contacts have been refreshed.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to import contacts: $e', snackPosition: SnackPosition.BOTTOM);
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

      // cache for subsequent fast loads
      await _saveCache(registered);
    } catch (e) {
      // optionally show snackbar
      // Get.snackbar('Error', 'Failed to load contacts: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// filtered list used by UI
  List<ContactModel> get filteredContacts {
    if (searchQuery.value.trim().isEmpty) return contacts;
    final q = searchQuery.value.trim().toLowerCase();
    return contacts.where((c) {
      final name = c.name.toLowerCase();
      final phone = c.phoneNumber;
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  void startChat(ContactModel contact) {
    // your routing logic — send contact as argument
    Get.toNamed('/chatscreen', arguments: contact);
  }
}
