// lib/presentation/profile/viewmodel/profile_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:developer' as developer;
import 'dart:io';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxString name = ''.obs;
  final RxString email = ''.obs;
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
          email.value = userDoc.data()?['email'] ?? user.email ?? '';
          profileImage.value = userDoc.data()?['profileImage'] ?? '';
          nameController.text = name.value;
          developer.log('User data fetched: ${userDoc.data()}', name: 'ProfileController');
        } else {
          email.value = user.email ?? '';
          developer.log('No user doc found for UID: ${user.uid}', name: 'ProfileController');
        }
      } else {
        Get.snackbar('Error', 'User not logged in');
        developer.log('Fetch error: User not logged in', name: 'ProfileController');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data: $e');
      developer.log('Fetch error: $e', name: 'ProfileController');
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
          developer.log('Image uploaded: $downloadUrl', name: 'ProfileController');
        } else {
          Get.snackbar('Error', 'User not logged in');
          developer.log('Image pick error: User not logged in', name: 'ProfileController');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick or upload image: $e');
      developer.log('Image pick error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProfileChanges() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in');
        developer.log('Save error: User not logged in', name: 'ProfileController');
        return;
      }

      if (nameController.text.trim().isEmpty) {
        Get.snackbar('Error', 'Name cannot be empty');
        developer.log('Save error: Name cannot be empty', name: 'ProfileController');
        return;
      }

      await _firestore.collection('users').doc(user.uid).update({
        'name': nameController.text.trim(),
        'profileImage': profileImage.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      name.value = nameController.text.trim();
      Get.snackbar('Success', 'Profile updated successfully');
      developer.log('Profile updated for UID: ${user.uid}', name: 'ProfileController');
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e');
      developer.log('Save error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in');
        developer.log('Delete error: User not logged in', name: 'ProfileController');
        return;
      }

      final mediaDocs = await _firestore
          .collection('user_media')
          .where('uid', isEqualTo: user.uid)
          .get();
      for (var doc in mediaDocs.docs) {
        await doc.reference.delete();
        developer.log('Deleted user_media doc: ${doc.id}', name: 'ProfileController');
      }

      final storageRef = _storage.ref().child('user_media/${user.uid}');
      try {
        final listResult = await storageRef.listAll();
        for (var item in listResult.items) {
          await item.delete();
          developer.log('Deleted storage item: ${item.fullPath}', name: 'ProfileController');
        }
      } catch (e) {
        developer.log('Storage deletion error: $e', name: 'ProfileController');
      }

      final supportDocs = await _firestore
          .collection('help_and_support')
          .where('uid', isEqualTo: user.uid)
          .get();
      for (var doc in supportDocs.docs) {
        await doc.reference.delete();
        developer.log('Deleted help_and_support doc: ${doc.id}', name: 'ProfileController');
      }

      await _firestore.collection('users').doc(user.uid).delete();
      developer.log('Deleted user doc: ${user.uid}', name: 'ProfileController');

      await user.delete();
      developer.log('Deleted Firebase Auth user: ${user.uid}', name: 'ProfileController');

      Get.snackbar('Success', 'Account deleted successfully');
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete account: $e');
      developer.log('Delete error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}