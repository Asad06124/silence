import 'package:get/get.dart';
import 'package:silence/core/services/firebase_service.dart';
import 'package:silence/core/services/user_status_service.dart';
import 'package:silence/presentation/auth/create%20account/viewmodel/create_Account_controller.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/camera_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_and_share_controller.dart';
import 'package:silence/presentation/camera/view/viewmodel/review_video_and_share_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/view/bottom_navigation_bar_screen.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/translation_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FirebaseService>()) {
      Get.put(FirebaseService.instance, permanent: true);
    }

    if (!Get.isRegistered<UserStatusService>()) {
      Get.put(UserStatusService(), permanent: true);
    }

    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController(), permanent: true);
    }

    if (!Get.isRegistered<CreateAccountController>()) {
      Get.put(CreateAccountController(), permanent: true);
    }

    if (!Get.isRegistered<BottomNavController>()) {
      Get.put(BottomNavController(), permanent: true);
    }

    if (!Get.isRegistered<InboxController>()) {
      Get.put(InboxController(), permanent: true);
    }

    if (!Get.isRegistered<StatusController>()) {
      Get.put(StatusController(), permanent: true);
    }

    Get.lazyPut(() => AppCameraController(), fenix: true);
    Get.lazyPut(() => ContactsController(), fenix: true);
    Get.lazyPut(() => ReviewAndShareController());
    Get.lazyPut(() => ReviewVideoAndShareController());
    if (!Get.isRegistered<TranslationController>()) {
      Get.put(TranslationController());
    }
  }
}
