
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/bindings/app_binding.dart';

import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/notifications_service.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/invite_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'firebase_options.dart';
import 'core/theme/theme.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'dart:developer' as developer;

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  developer.log('Handling background message: ${message.messageId}', name: 'FirebaseMessaging');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize GetStorage
  await GetStorage.init();

  // Initialize services and controllers
  Get.put(AuthService(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(NotificationService(), permanent: true);
  Get.lazyPut<StatusController>(() => StatusController());
  Get.lazyPut<InboxController>(() => InboxController());
  Get.lazyPut<ContactsController>(() => ContactsController());
  Get.lazyPut<InviteController>(() => InviteController());

  // Initialize NotificationService
  final notificationService = Get.find<NotificationService>();
  await notificationService.initialize();

  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Lock status bar icons to white
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Android → white
    statusBarBrightness: Brightness.dark, // iOS → white
  ));

  // Check Firebase user for initial route
  final user = FirebaseAuth.instance.currentUser;
  final initialRoute = user == null ? AppRoutes.login : AppRoutes.navigationbar;

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        return OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            final bool isMobile = screenWidth < 600;
            final bool isTablet = screenWidth >= 600 && screenWidth < 1100;
            final bool isDesktop = screenWidth >= 1100;

            // Pick design size dynamically based on device
            late Size designSize;
            if (isDesktop) {
              designSize = isLandscape
                  ? const Size(1440, 1024) // Desktop landscape
                  : const Size(1024, 1440); // Desktop portrait
            } else if (isTablet) {
              designSize = isLandscape
                  ? const Size(1024, 768) // Tablet landscape
                  : const Size(768, 1024); // Tablet portrait
            } else {
              designSize = isLandscape
                  ? const Size(812, 375) // Mobile landscape
                  : const Size(375, 812); // Mobile portrait
            }

            return ScreenUtilInit(
              designSize: designSize,
              minTextAdapt: true,
              splitScreenMode: true,
              useInheritedMediaQuery: true,
              builder: (context, child) {
                return GetMaterialApp(
                  title: "Silence",
                  initialBinding: AppBinding(),
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: ThemeMode.light,
                  initialRoute: initialRoute,
                  getPages: AppPages.routes,
                );
              },
            );
          },
        );
      },
    );
  }
}
