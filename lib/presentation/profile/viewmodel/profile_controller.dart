// lib/presentation/profile/viewmodel/profile_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final RxBool isLoading = false.obs;

  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in', duration: Duration(seconds: 5));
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

      Get.snackbar('Success', 'Account deleted successfully', duration: Duration(seconds: 5));
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete account: $e', duration: Duration(seconds: 5));
      developer.log('Delete error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _auth.signOut();
      developer.log('User signed out', name: 'ProfileController');
      Get.snackbar('Success', 'Logged out successfully', duration: Duration(seconds: 5));
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', 'Failed to log out: $e', duration: Duration(seconds: 5));
      developer.log('Logout error: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }
}