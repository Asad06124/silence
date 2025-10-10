import 'package:silence/core/services/chat/contacts_service.dart';
import 'package:silence/core/services/chat/firestore_user_service.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';


class ContactRepository {
  final ContactsService _deviceService = ContactsService();
  final FirestoreUserService _userService = FirestoreUserService();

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
