import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'dart:developer' as developer;

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxBool isLoading = false.obs;

  /// Handles the complete deletion process for the user account.
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          easy.tr('error_title'), // ✅ Correct localization usage
          easy.tr('error_not_logged_in'),
          duration: const Duration(seconds: 5),
        );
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

      // 4. Delete the user's profile document
      await _firestore.collection('users').doc(uid).delete();
      developer.log('Deleted user profile doc: $uid', name: 'ProfileController');

      // 5. Delete the Firebase Auth user
      await user.delete();
      developer.log('Deleted Firebase Auth user: $uid', name: 'ProfileController');

      Get.snackbar(
        easy.tr('success_title'),
        easy.tr('account_deleted_success'),
        duration: const Duration(seconds: 5),
      );

      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar(
        easy.tr('error_title'),
        easy.tr('account_delete_failed', args: [e.toString()]),
        duration: const Duration(seconds: 8),
      );
      developer.log('Delete error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles logout process
  Future<void> logout() async {
    try {
      isLoading.value = true;

      final authController = Get.find<AuthController>();
      await authController.logout();

      developer.log('User signed out via AuthController', name: 'ProfileController');
      Get.snackbar(
        easy.tr('success_title'),
        easy.tr('logout_success'),
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      Get.snackbar(
        easy.tr('error_title'),
        easy.tr('logout_failed', args: [e.toString()]),
        duration: const Duration(seconds: 5),
      );
      developer.log('Logout error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }
}
