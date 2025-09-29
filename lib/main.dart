// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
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

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: ThemeMode.light,
                  initialRoute: AppRoutes.login,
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