// lib/presentation/auth/create_account/viewmodel/create_account_controller.dart
import 'dart:developer' as developer;
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateAccountController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxString name = ''.obs;
  final Rx<XFile?> profileImage = Rx<XFile?>(null);
  final RxString profileImageUrl = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadExistingUserData();
  }

  Future<void> loadExistingUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        name.value = data['name'] ?? '';
        profileImageUrl.value = data['profileImage'] ?? '';
      }
    } catch (e) {
      print('Error loading existing user data: $e');
    }
  }

  Future<void> _loadExistingUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        final data = doc.data();
        if (data != null) {
          name.value = data['name'] ?? '';
          profileImageUrl.value = data['profileImage'] ?? '';
          developer.log(
            'Existing user data loaded: $data',
            name: 'CreateAccountController',
          );
        } else {
          developer.log(
            'No existing user document found',
            name: 'CreateAccountController',
          );
        }
      }
    } catch (e) {
      developer.log(
        'Error loading user data: $e',
        name: 'CreateAccountController',
      );
    }
  }

  void setName(String value) {
    name.value = value.trim();
  }

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profileImage.value = image;
    }
  }

  Future<void> completeProfile() async {
    if (name.value.isEmpty) {
      Get.snackbar('Error', 'Please enter your name');
      return;
    }

    isLoading.value = true;
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'No user logged in');
        return;
      }

      String? downloadUrl = profileImageUrl.value.isNotEmpty
          ? profileImageUrl.value
          : null;

      // Upload new profile image if user picked one
      if (profileImage.value != null) {
        final storageRef = _storage.ref().child(
          'user_profiles/${user.uid}.jpg',
        );
        await storageRef.putFile(File(profileImage.value!.path));
        downloadUrl = await storageRef.getDownloadURL();
      }

      // Update Firestore (merge true keeps existing data)
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'phoneNumber': user.phoneNumber,
        'name': name.value,
        'profileImage': downloadUrl,
        'isProfileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Save local flag
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isProfileCompleted_${user.uid}', true);

      Get.offAllNamed('/navigationbar');
    } catch (e, st) {
      developer.log(
        'Error completing profile: $e',
        name: 'CreateAccountController',
        stackTrace: st,
      );
      Get.snackbar('Error', 'Failed to save profile: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
