import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class DrawerControllerX extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Handle Help & Support tap
  void goToHelpSupport() {
    Get.toNamed('/helpandsupport');
  }

  /// Handle Archive tap
  void goToArchive() {
    Get.toNamed('/archivechat');
  }

  /// Handle Play Store tap (you can add actual launch URL logic later)
  void rateOnPlayStore() {
    // Add URL launcher logic if needed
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
