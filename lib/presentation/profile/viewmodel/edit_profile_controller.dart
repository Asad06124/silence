// lib/presentation/profile/viewmodel/edit_profile_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:developer' as developer;
import 'dart:io';

class EditProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxString name = ''.obs;
  final RxString profileImage = ''.obs;
  final RxBool isLoading = false.obs;
  final TextEditingController nameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user != null) {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          name.value = userDoc.data()?['name'] ?? '';
          profileImage.value = userDoc.data()?['profileImage'] ?? '';
          nameController.text = name.value;
          developer.log('User data fetched: ${userDoc.data()}', name: 'EditProfileController');
        } else {
          developer.log('No user doc found for UID: ${user.uid}', name: 'EditProfileController');
        }
      } else {
        Get.snackbar('Error', 'User not logged in', duration: Duration(seconds: 5));
        developer.log('Fetch error: User not logged in', name: 'EditProfileController');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data: $e', duration: Duration(seconds: 5));
      developer.log('Fetch error: $e', name: 'EditProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        isLoading.value = true;
        final user = _auth.currentUser;
        if (user != null) {
          final storageRef = _storage.ref().child('user_media/${user.uid}/profile_image.jpg');
          await storageRef.putFile(File(pickedFile.path));
          final downloadUrl = await storageRef.getDownloadURL();
          profileImage.value = downloadUrl;
          developer.log('Image uploaded: $downloadUrl', name: 'EditProfileController');
        } else {
          Get.snackbar('Error', 'User not logged in', duration: Duration(seconds: 5));
          developer.log('Image pick error: User not logged in', name: 'EditProfileController');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick or upload image: $e', duration: Duration(seconds: 5));
      developer.log('Image pick error: $e', name: 'EditProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProfileChanges() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in', duration: Duration(seconds: 5));
        developer.log('Save error: User not logged in', name: 'EditProfileController');
        return;
      }

      if (nameController.text.trim().isEmpty) {
        Get.snackbar('Error', 'Name cannot be empty', duration: Duration(seconds: 5));
        developer.log('Save error: Name cannot be empty', name: 'EditProfileController');
        return;
      }

      developer.log('Updating profile: name=${nameController.text.trim()}, image=${profileImage.value}', name: 'EditProfileController');
      await _firestore.collection('users').doc(user.uid).update({
        'name': nameController.text.trim(),
        'profileImage': profileImage.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      name.value = nameController.text.trim();
      developer.log('Profile updated for UID: ${user.uid}', name: 'EditProfileController');
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        duration: Duration(seconds: 5),
        backgroundColor: const Color(0xFF9C6ADE),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      developer.log('Showing snackbar', name: 'EditProfileController');
      await Future.delayed(Duration(seconds: 2)); // Ensure snackbar is visible
      developer.log('Navigating back', name: 'EditProfileController');
      try {
        Get.back();
      } catch (e) {
        developer.log('Get.back failed: $e', name: 'EditProfileController');
        Navigator.pop(Get.context!);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e', duration: Duration(seconds: 5));
      developer.log('Save error: $e', name: 'EditProfileController');
    } finally {
      isLoading.value = false;
      developer.log('Finished saveProfileChanges', name: 'EditProfileController');
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}