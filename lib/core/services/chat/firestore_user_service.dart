import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

class FirestoreUserService {
  final _firestore = FirebaseFirestore.instance;

  Future<List<ContactModel>> getRegisteredUsers() async {
    final snapshot = await _firestore.collection('users').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ContactModel(
        name: data['name'] ?? '',
        phoneNumber: data['phoneNumber'] ?? '',
        imageUrl: data['profileImage'],
        isRegistered: true,
      );
    }).toList();
  }
}
