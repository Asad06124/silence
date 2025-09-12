import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'core/theme/theme.dart'; // Custom theme file
import 'core/routes/app_pages.dart'; // Route management
import 'core/routes/app_routes.dart'; // Route names

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Match your Figma artboard (e.g., iPhone 13)
      minTextAdapt: true, // Auto-adapt text sizes
      splitScreenMode: true, // Handle foldables/split screens
      builder: (context, child) {
        return GetMaterialApp(
          title: "Silence", // Your app name
          debugShowCheckedModeBanner: false,

          // ✅ Theme setup
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light, // Can switch dynamically later

          // ✅ Routing setup
          initialRoute: AppRoutes.splash, // Start from splash screen
          getPages: AppPages.routes,

          // ✅ Bindings setup (optional for now, add as needed)
          // initialBinding: InitialBinding(),
        );
      },
    );
  }
}