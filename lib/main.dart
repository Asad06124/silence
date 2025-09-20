import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ Required for orientation control
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'core/theme/theme.dart'; // Custom theme file
import 'core/routes/app_pages.dart'; // Route management
import 'core/routes/app_routes.dart'; // Route names

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    
  ]);
   // ✅ Set status bar style (white icons on dark/primary background)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // make it blend with AppBar
    statusBarIconBrightness: Brightness.light, // white icons for Android
    statusBarBrightness: Brightness.dark, // white icons for iOS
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

            // ✅ Pick design size dynamically based on device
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
              useInheritedMediaQuery: true, // ✅ important for responsiveness
              builder: (context, child) {
                return GetMaterialApp(
                  title: "Silence", // Your app name
                  debugShowCheckedModeBanner: false,

                  // ✅ Theme setup
                  theme: AppTheme.lightTheme,

                  darkTheme: AppTheme.darkTheme,
                  themeMode: ThemeMode.light, // Can switch dynamically later

                  // ✅ Routing setup
                  initialRoute: AppRoutes.navigationbar, // Start from splash screen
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
