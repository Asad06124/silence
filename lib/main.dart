// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/bindings/app_binding.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/invite_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'firebase_options.dart';
import 'core/theme/theme.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
//  Get.put(ContactsController(), permanent: true);
//  Get.put(InviteController(), permanent: true);
 Get.lazyPut<StatusController>(() => StatusController());
  Get.lazyPut<InboxController>(() => InboxController());

  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Lock status bar icons to white from app start
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Android → white
    statusBarBrightness: Brightness.dark, // iOS → white
  ));

  // ✅ Check Firebase user before running app
  final user = FirebaseAuth.instance.currentUser;
  final initialRoute = user == null ? AppRoutes.login : AppRoutes.navigationbar; 
  // 👆 Change AppRoutes.bottomNavBar to whatever your home screen route is
WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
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
        final screenHeight = constraints.maxHeight;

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
                  : const Size(375, 812); // Mobile portrait (Figma size)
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
                  initialRoute: initialRoute, // ✅ Dynamic route based on login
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
