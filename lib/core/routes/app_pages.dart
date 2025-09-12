// lib/core/routes/app_pages.dart
import 'package:get/get.dart';
import 'package:silence/presentation/splash/view/splash_screen.dart';

import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      //binding: SplashBinding(),
    ),
    // GetPage(
    //   name: AppRoutes.login,
    //   page: () => const LoginScreen(),
    //   binding: AuthBinding(),
    // ),
    // GetPage(
    //   name: AppRoutes.home,
    //   page: () => const HomeScreen(),
    //   // HomeBinding if needed
    // ),
    // Add Chat, Profile, Contacts, etc here
  ];
}
