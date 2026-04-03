// lib/presentation/contacts/viewmodel/invite_controller.dart
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:silence/core/repositories/contact_repository.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class InviteController extends GetxController {
  final ContactRepository _repo = ContactRepository();
  final GetStorage _box = GetStorage();

  final RxList<ContactModel> contacts = <ContactModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  static const _kCachedUnregistered = 'cached_contacts_unregistered';

  @override
  void onInit() {
    super.onInit();

    _loadCached();

    debounce(searchQuery, (_) {
      contacts.refresh();
    }, time: const Duration(milliseconds: 300));

    // load fresh after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadContacts();
    });
  }

  void _loadCached() {
    try {
      final raw = _box.read(_kCachedUnregistered);
      if (raw != null && raw is String && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw) as List;
        final list = decoded.map((e) => ContactModel.fromJson(Map<String, dynamic>.from(e))).toList();
        contacts.assignAll(list);
      }
    } catch (_) {}
  }

  Future<void> _saveCache(List<ContactModel> list) async {
    try {
      final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
      await _box.write(_kCachedUnregistered, encoded);
    } catch (_) {}
  }

  Future<void> loadContacts() async {
    try {
      isLoading.value = true;
      final data = await _repo.getContactsSplit();
      final unregistered = data['unregistered'] ?? <ContactModel>[];
      contacts.assignAll(unregistered);
      await _saveCache(unregistered);
    } catch (e) {
      // Get.snackbar('Error', 'Failed to load invite contacts: $e');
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

  /// Invite via share sheet (preferred) or SMS fallback
  Future<void> invite(ContactModel contact) async {
    final text = 'Hey! Join me on Silence App — it\'s awesome! 🔒\nDownload: https://play.google.com/store/apps/details?id=com.jeuxdeveloper.silence';
    try {
      // Prefer share sheet for many options
      await Share.share(text, subject: 'Join me on Silence');

      // NOTE: Share will open a chooser. If share fails, fallback to sms:
    } catch (e) {
      final uri = Uri.parse('sms:${contact.phoneNumber}?body=${Uri.encodeComponent(text)}');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar('Error', 'Unable to open messaging app');
      }
    }
  }
}
