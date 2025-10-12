// lib/core/bindings/app_binding.dart
import 'package:get/get.dart';
import 'package:silence/core/services/firebase_service.dart';
import 'package:silence/presentation/auth/create%20account/viewmodel/create_Account_controller.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(FirebaseService.instance, permanent: true); // Use singleton instance
    Get.put(AuthController(), permanent: true); // Initialize AuthController globally
    Get.put(CreateAccountController(), permanent: true);
    Get.lazyPut(() => AppCameraController());
    Get.lazyPut(() => ContactsController(), fenix: true);

    // Controllers for review screens
    Get.lazyPut(() => ReviewAndShareController());
    Get.lazyPut(() => ReviewVideoAndShareController());
  }
}