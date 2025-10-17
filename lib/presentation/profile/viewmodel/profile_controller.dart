import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxBool isLoading = false.obs;

  /// Handles the complete deletion process for the user account.
  /// This includes deleting all related data in Firestore, Storage,
  /// and finally the Firebase Auth user record itself.
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in', duration: const Duration(seconds: 5));
        developer.log('Delete error: User not logged in', name: 'ProfileController');
        return;
      }

      final uid = user.uid;

      // 1. Delete user-related media metadata from Firestore
      developer.log('Starting Firestore metadata cleanup for $uid', name: 'ProfileController');
      final mediaDocs = await _firestore
          .collection('user_media')
          .where('uid', isEqualTo: uid)
          .get();
      for (var doc in mediaDocs.docs) {
        await doc.reference.delete();
        developer.log('Deleted user_media doc: ${doc.id}', name: 'ProfileController');
      }

      // 2. Delete user folder and files from Firebase Storage
      developer.log('Starting Storage cleanup for $uid', name: 'ProfileController');
      final storageRef = _storage.ref().child('user_media/$uid');
      try {
        final listResult = await storageRef.listAll();
        for (var item in listResult.items) {
          await item.delete();
          developer.log('Deleted storage item: ${item.fullPath}', name: 'ProfileController');
        }
      } catch (e) {
        // Log the error but continue, as the folder might be empty or non-existent
        developer.log('Storage deletion error (ignored if path empty): $e', name: 'ProfileController');
      }

      // 3. Delete support documents from Firestore
      final supportDocs = await _firestore
          .collection('help_and_support')
          .where('uid', isEqualTo: uid)
          .get();
      for (var doc in supportDocs.docs) {
        await doc.reference.delete();
        developer.log('Deleted help_and_support doc: ${doc.id}', name: 'ProfileController');
      }

      // 4. Delete the user's profile document from Firestore
      await _firestore.collection('users').doc(uid).delete();
      developer.log('Deleted user profile doc: $uid', name: 'ProfileController');

      // 5. Delete the Firebase Auth user (crucial step)
      await user.delete();
      developer.log('Deleted Firebase Auth user: $uid', name: 'ProfileController');

      Get.snackbar('Success', 'Account deleted successfully', duration: const Duration(seconds: 5));
      
      // 6. Navigate to the login screen after deletion
      Get.offAllNamed('/login');

    } catch (e) {
      // NOTE: User deletion often fails if the user hasn't recently logged in (re-authentication required).
      Get.snackbar('Error', 'Failed to delete account: $e. Please re-authenticate and try again.', duration: const Duration(seconds: 8));
      developer.log('Delete error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles user sign-out and navigation to the login screen.
  Future<void> logout() async {
  try {
    isLoading.value = true;

    final authController = Get.find<AuthController>();
    await authController.logout(); // ✅ use centralized logout logic

    developer.log('User signed out via AuthController', name: 'ProfileController');
    Get.snackbar('Success', 'Logged out successfully', duration: const Duration(seconds: 5));
  } catch (e) {
    Get.snackbar('Error', 'Failed to log out: $e', duration: const Duration(seconds: 5));
    developer.log('Logout error: $e', name: 'ProfileController');
  } finally {
    isLoading.value = false;
  }
}

}
