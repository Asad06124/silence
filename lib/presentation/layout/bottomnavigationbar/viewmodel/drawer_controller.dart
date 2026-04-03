import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';

class DrawerControllerX extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive state for drawer user data
  final RxString drawerProfileImageUrl = ''.obs;
  final RxString drawerUserName = 'Guest'.obs;
  final RxString drawerPhoneNumber = 'No phone number'.obs; 

  StreamSubscription? _userProfileSubscription;

  @override
  void onInit() {
    super.onInit();
    // Start listening to the user profile when the controller initializes
    listenToUserProfile();
  }

  @override
  void onClose() {
    // Cancel the listener when the controller is closed
    _userProfileSubscription?.cancel();
    super.onClose();
  }

  /// Sets up a real-time listener for the user's profile document.
  void listenToUserProfile() {
    final user = _auth.currentUser;
    if (user == null) {
      developer.log('No user logged in, using default drawer values', name: 'DrawerController');
      return;
    }

    _userProfileSubscription?.cancel(); // Ensure only one listener is active

    _userProfileSubscription = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        drawerUserName.value = data['name'] ?? 'User';
        drawerProfileImageUrl.value = data['profileImage'] ?? '';
        drawerPhoneNumber.value = data['phoneNumber'] ?? 'No phone number';
        developer.log('Updated drawer data: ${data['name']}, ${data['phoneNumber']}', name: 'DrawerController');
      } else {
        drawerUserName.value = 'User';
        drawerPhoneNumber.value = 'No phone number';
        drawerProfileImageUrl.value = '';
        developer.log('User document not found for UID: ${user.uid}', name: 'DrawerController');
      }
    }, onError: (error) {
      developer.log('Error streaming drawer user profile: $error', name: 'DrawerController');
      drawerUserName.value = 'Error';
      drawerPhoneNumber.value = 'Error fetching data';
      drawerProfileImageUrl.value = '';
      Get.snackbar('Error', 'Failed to load user profile: $error', snackPosition: SnackPosition.BOTTOM);
    });
  }

  /// Handle Help & Support tap
  void goToHelpSupport() {
    try {
      Get.back(); // Close drawer first
      Get.toNamed('/helpandsupport');
      developer.log('Navigated to /helpandsupport', name: 'DrawerController');
    } catch (e) {
      developer.log('Failed to navigate to /helpandsupport: $e', name: 'DrawerController');
      Get.snackbar('Error', 'Failed to open Help & Support: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Handle Archive tap
  void goToArchive() {
    try {
      Get.back(); // Close drawer first
      Get.toNamed('/archivechat');
      developer.log('Navigated to /archivechat', name: 'DrawerController');
    } catch (e) {
      developer.log('Failed to navigate to /archivechat: $e', name: 'DrawerController');
      Get.snackbar('Error', 'Failed to open Archive: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Handle Play Store tap
  void rateOnPlayStore() {
    try {
      Get.back(); // Close drawer
      developer.log('Rate on Play Store tapped', name: 'DrawerController');
      Get.snackbar('Info', 'Play Store rating not implemented yet', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      developer.log('Error in rateOnPlayStore: $e', name: 'DrawerController');
      Get.snackbar('Error', 'Failed to rate on Play Store: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Handle Logout
 Future<void> logout() async {
  try {
    Get.back(); // Close drawer

    final authController = Get.find<AuthController>();
    await authController.logout(); // ✅ use centralized logout logic

    developer.log('User logged out via AuthController', name: 'DrawerController');
    Get.snackbar('Success', 'Logged out successfully', snackPosition: SnackPosition.BOTTOM);
  } catch (e) {
    developer.log('Error during logout: $e', name: 'DrawerController');
    Get.snackbar('Error', 'Failed to logout: $e', snackPosition: SnackPosition.BOTTOM);
  }
}

}