import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

class DrawerControllerX extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive state for drawer user data
  final RxString drawerProfileImageUrl = ''.obs;
  final RxString drawerUserName = 'Guest'.obs;
  // This now holds the phone number fetched from Firestore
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
      // Keep default values if user is not logged in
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
        // Pulling the 'phoneNumber' field from the user document
        drawerPhoneNumber.value = data['phoneNumber'] ?? 'No phone number'; 
      } else {
        // Handle case where document might not exist yet
        drawerUserName.value = 'User';
        drawerPhoneNumber.value = 'No phone number';
        drawerProfileImageUrl.value = '';
      }
    }, onError: (error) {
      developer.log('Error streaming drawer user profile: $error', name: 'DrawerController');
      drawerUserName.value = 'Error';
      drawerPhoneNumber.value = 'Error fetching data';
      drawerProfileImageUrl.value = '';
    });
  }


  /// Handle Help & Support tap
  void goToHelpSupport() {
    Get.toNamed('/helpandsupport');
    Get.back(); // Close drawer
  }

  /// Handle Archive tap
  void goToArchive() {
    Get.toNamed('/archivechat');
    Get.back(); // Close drawer
  }

  /// Handle Play Store tap (you can add actual launch URL logic later)
  void rateOnPlayStore() {
    // Add URL launcher logic if needed
    Get.back(); // Close drawer
  }

  /// ✅ Handle Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', 'Failed to logout: $e');
    }
  }
}
