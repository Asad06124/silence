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
    // ✅ Global Services
    Get.put(FirebaseService.instance, permanent: true);

    // ✅ Auth-related
    Get.put(UserStatusService(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(CreateAccountController(), permanent: true);

    // ✅ Navigation and Inbox
    Get.put(BottomNavController(), permanent: true);
    Get.put(InboxController(), permanent: true);
    Get.put(StatusController(), permanent: true);

    // ✅ Camera-related (lazy, only when needed)
    Get.lazyPut(() => AppCameraController(), fenix: true);

    // ✅ Contacts
    Get.lazyPut(() => ContactsController(), fenix: true);

    // ✅ Review Screens
    Get.lazyPut(() => ReviewAndShareController());
    Get.lazyPut(() => ReviewVideoAndShareController());
    Get.put(TranslationController());
    


  }
}