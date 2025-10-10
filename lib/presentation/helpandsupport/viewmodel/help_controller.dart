// lib/presentation/help_and_support/viewmodel/help_and_support_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
        Get.snackbar('Error', 'User not logged in');
        developer.log('Fetch error: User not logged in', name: 'HelpAndSupportController');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data: $e');
      developer.log('Fetch error: $e', name: 'HelpAndSupportController');
    }
  }

  // Validate form inputs
  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Name is required');
      return false;
    }
    if (contactController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Contact number is required');
      return false;
    }
    if (!RegExp(r'^\+?\d{10,15}$').hasMatch(contactController.text.trim())) {
      Get.snackbar('Error', 'Invalid contact number');
      return false;
    }
    if (emailController.text.trim().isNotEmpty &&
        !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailController.text.trim())) {
      Get.snackbar('Error', 'Invalid email address');
      return false;
    }
    if (feedbackController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Feedback is required');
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
        Get.snackbar('Error', 'User not logged in');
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

      Get.snackbar('Success', 'Feedback submitted successfully');
      developer.log('Feedback submitted for UID: ${user.uid}', name: 'HelpAndSupportController');
      // Clear form
      emailController.clear();
      feedbackController.clear();
    } catch (e) {
      Get.snackbar('Error', 'Failed to submit feedback: $e');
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