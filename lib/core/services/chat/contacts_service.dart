import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class ContactsService {
  Future<List<ContactModel>> getDeviceContacts() async {
    if (!await FlutterContacts.requestPermission()) return [];

    final contacts = await FlutterContacts.getContacts(withProperties: true);
    return contacts.map((c) {
      final phone = c.phones.isNotEmpty ? c.phones.first.number : '';
      return ContactModel(
        name: c.displayName,
        phoneNumber: phone,
        initials: c.displayName.isNotEmpty
            ? c.displayName[0].toUpperCase()
            : '?',
      );
    }).toList();
  }
}
