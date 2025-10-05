// lib/presentation/auth/create_account/viewmodel/create_account_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;
import 'dart:io';

class CreateAccountController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxString name = ''.obs;
  final Rx<XFile?> profileImage = Rx<XFile?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    developer.log('CreateAccountController initialized', name: 'CreateAccountController');
  }

  void setName(String value) {
    name.value = value.trim();
    developer.log('Name updated: ${name.value}', name: 'CreateAccountController');
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profileImage.value = image;
      developer.log('Profile image selected: ${image.path}', name: 'CreateAccountController');
    }
  }

  Future<void> completeProfile() async {
    if (name.value.isEmpty) {
      Get.snackbar('Error', 'Please enter your name', duration: const Duration(seconds: 5));
      developer.log('Name is empty', name: 'CreateAccountController');
      return;
    }

    isLoading.value = true;
    try {
      final user = _auth.currentUser;
      developer.log('Current user: ${user?.uid}, Phone: ${user?.phoneNumber}', name: 'CreateAccountController');
      if (user == null) {
        Get.snackbar('Error', 'No user logged in', duration: const Duration(seconds: 5));
        developer.log('No user logged in', name: 'CreateAccountController');
        isLoading.value = false;
        return;
      }

      final userData = {
        'uid': user.uid,
        'phoneNumber': user.phoneNumber,
        'name': name.value,
        'profileImage': null,
        'createdAt': FieldValue.serverTimestamp(),
        'isProfileCompleted': true,
      };

      // Upload profile image if selected
      if (profileImage.value != null) {
        final storageRef = _storage.ref().child('user_profiles').child('${user.uid}.jpg');
        await storageRef.putFile(File(profileImage.value!.path));
        final downloadUrl = await storageRef.getDownloadURL();
        userData['profileImage'] = downloadUrl;
        developer.log('Profile image uploaded: $downloadUrl', name: 'CreateAccountController');
      }

      // Save to Firestore
      await _firestore.collection('users').doc(user.uid).set(userData);
      developer.log('User data saved successfully for UID: ${user.uid}', name: 'CreateAccountController');

      // Verify document
      final docSnapshot = await _firestore.collection('users').doc(user.uid).get();
      if (docSnapshot.exists) {
        developer.log('Verified: User document exists with data: ${docSnapshot.data()}', name: 'CreateAccountController');
      } else {
        developer.log('Warning: User document not found after write', name: 'CreateAccountController');
      }

      // Set profile completion flag in shared_preferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isProfileCompleted_${user.uid}', true);
        developer.log('Profile completion flag set to true for UID: ${user.uid}', name: 'CreateAccountController');
      } catch (e) {
        developer.log('Error setting shared_preferences: $e', name: 'CreateAccountController');
        Get.snackbar('Warning', 'Profile saved, but failed to set local flag: $e', duration: const Duration(seconds: 5));
      }

      // Navigate to the next screen
      Get.offAllNamed('/navigationbar');
    } catch (e, stackTrace) {
      developer.log('Error saving profile: $e', name: 'CreateAccountController', stackTrace: stackTrace);
      Get.snackbar('Error', 'Failed to create profile: $e', duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }
}