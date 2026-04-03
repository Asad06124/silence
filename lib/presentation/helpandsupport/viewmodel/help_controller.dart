// lib/presentation/help_and_support/viewmodel/help_and_support_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'dart:developer' as developer;

class HelpAndSupportController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController feedbackController = TextEditingController();

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  // Fetch user data from Firestore
  Future<void> fetchUserData() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          nameController.text = userDoc.data()?['name'] ?? '';
          contactController.text = userDoc.data()?['phoneNumber'] ?? user.phoneNumber ?? '';
          developer.log('User data fetched: ${userDoc.data()}', name: 'HelpAndSupportController');
        } else {
          contactController.text = user.phoneNumber ?? '';
          developer.log('No user doc found for UID: ${user.uid}', name: 'HelpAndSupportController');
        }
      } else {
        Get.snackbar(easy.tr('error'), easy.tr('user_not_logged_in'));
        developer.log('Fetch error: User not logged in', name: 'HelpAndSupportController');
      }
    } catch (e) {
      Get.snackbar(easy.tr('error'), easy.tr('failed_fetch_user_data', args: [e.toString()]));
      developer.log('Fetch error: $e', name: 'HelpAndSupportController');
    }
  }

  // Validate form inputs
  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(easy.tr('error'), easy.tr('name_required'));
      return false;
    }
    if (contactController.text.trim().isEmpty) {
      Get.snackbar(easy.tr('error'), easy.tr('contact_required'));
      return false;
    }
    if (!RegExp(r'^\+?\d{10,15}$').hasMatch(contactController.text.trim())) {
      Get.snackbar(easy.tr('error'), easy.tr('invalid_contact'));
      return false;
    }
    if (emailController.text.trim().isNotEmpty &&
        !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailController.text.trim())) {
      Get.snackbar(easy.tr('error'), easy.tr('invalid_email'));
      return false;
    }
    if (feedbackController.text.trim().isEmpty) {
      Get.snackbar(easy.tr('error'), easy.tr('feedback_required'));
      return false;
    }
    return true;
  }

  // Submit form to Firestore
  Future<void> submitForm() async {
    if (!validateForm()) return;

    isLoading.value = true;
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(easy.tr('error'), easy.tr('user_not_logged_in'));
        developer.log('Submit error: User not logged in', name: 'HelpAndSupportController');
        return;
      }

      await _firestore.collection('help_and_support').add({
        'uid': user.uid,
        'name': nameController.text.trim(),
        'contactNumber': contactController.text.trim(),
        'email': emailController.text.trim(),
        'feedback': feedbackController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(easy.tr('success'), easy.tr('feedback_submitted'));
      developer.log('Feedback submitted for UID: ${user.uid}', name: 'HelpAndSupportController');

      // Clear form
      emailController.clear();
      feedbackController.clear();
    } catch (e) {
      Get.snackbar(easy.tr('error'), easy.tr('failed_submit_feedback', args: [e.toString()]));
      developer.log('Submit error: $e', name: 'HelpAndSupportController');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    contactController.dispose();
    emailController.dispose();
    feedbackController.dispose();
    super.onClose();
  }
}
