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

    // ✅ Global Services

    Get.put(FirebaseService.instance, permanent: true);



    // ✅ Auth-related

    Get.put(AuthController(), permanent: true);

    Get.put(CreateAccountController(), permanent: true);



    // ✅ Camera-related (lazy, only when needed)

    Get.lazyPut(() => AppCameraController(),fenix: true);



    // ✅ Contacts

    Get.lazyPut(() => ContactsController(), fenix: true);



    // ✅ Review Screens

    Get.lazyPut(() => ReviewAndShareController());

    Get.lazyPut(() => ReviewVideoAndShareController());

  }

}

