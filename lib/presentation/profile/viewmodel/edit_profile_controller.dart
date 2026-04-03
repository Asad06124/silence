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
        Get.snackbar('Error', 'User not logged in', duration: const Duration(seconds: 5));
        developer.log('Fetch error: User not logged in', name: 'EditProfileController');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data: $e', duration: const Duration(seconds: 5));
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
          Get.snackbar('Error', 'User not logged in', duration: const Duration(seconds: 5));
          developer.log('Image pick error: User not logged in', name: 'EditProfileController');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick or upload image: $e', duration: const Duration(seconds: 5));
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
        Get.snackbar('Error', 'User not logged in', duration: const Duration(seconds: 5));
        developer.log('Save error: User not logged in', name: 'EditProfileController');
        return;
      }

      final newName = nameController.text.trim();

      if (newName.isEmpty) {
        Get.snackbar('Error', 'Name cannot be empty', duration: const Duration(seconds: 5));
        developer.log('Save error: Name cannot be empty', name: 'EditProfileController');
        return;
      }

      developer.log('Updating profile: name=$newName, image=${profileImage.value}', name: 'EditProfileController');
      
      // Update Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'name': newName,
        'profileImage': profileImage.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      name.value = newName;
      developer.log('Profile updated for UID: ${user.uid}', name: 'EditProfileController');
      
      // 1. Show success message
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        duration: const Duration(seconds: 3),
        backgroundColor: const Color(0xFF9C6ADE),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );

      // 2. Navigate back to the previous screen
      developer.log('Navigating back', name: 'EditProfileController');
      Get.back();

    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e', duration: const Duration(seconds: 5));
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
