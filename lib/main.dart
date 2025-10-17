import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:silence/core/bindings/app_binding.dart';
import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/notifications_service.dart';
import 'package:silence/core/services/permission_manager.dart';
import 'package:silence/core/services/user_status_service.dart';
import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/invite_controller.dart';
import 'package:silence/presentation/language/viewmodel/language_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'firebase_options.dart';
import 'core/theme/theme.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  developer.log(
    'Handling background message: ${message.messageId}',
    name: 'FirebaseMessaging',
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool localizationAvailable = true;
  Locale startLocale = const Locale('en', 'US');

  // ✅ Step 1: Localization setup
  try {
    await rootBundle.loadString('assets/translations/en-US.json');
    await EasyLocalization.ensureInitialized();

    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language');
    if (savedLang != null && savedLang.contains('_')) {
      final parts = savedLang.split('_');
      startLocale = Locale(parts[0], parts[1]);
    }
  } catch (e, s) {
    localizationAvailable = false;
    developer.log(
      "⚠️ Localization disabled: Missing or invalid translation files. Defaulting to English UI.",
      name: "Localization",
      error: e,
      stackTrace: s,
    );
  }

  // ✅ Step 2: Firebase setup
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // ✅ Step 3: Local storage and services
  await GetStorage.init();
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

  if (isFirstLaunch) {
    await prefs.setBool('isFirstLaunch', false);
  }

  Get.put(AuthService(), permanent: true);
  Get.put(UserStatusService(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(NotificationService(), permanent: true);
  Get.lazyPut(() => StatusController());
  Get.lazyPut(() => InboxController());
  Get.lazyPut(() => ContactsController());
  Get.lazyPut(() => InviteController());
  final languageController = Get.put(LanguageController());
Get.put(PermissionManager(), permanent: true);

  final notificationService = Get.find<NotificationService>();
  await notificationService.initialize();

  // ✅ Step 4: UI setup
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // ✅ Step 5: Route setup
  
  String initialRoute = AppRoutes.splash;

  if (!isFirstLaunch) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      initialRoute = AppRoutes.login;
    } else {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        final data = doc.data();
        final isProfileCompleted = data != null && (data['isProfileCompleted'] == true);

        initialRoute = isProfileCompleted
            ? AppRoutes.navigationbar
            : AppRoutes.createAccount;
      } catch (e) {
        developer.log('Error checking profile completion: $e', name: 'main');
        initialRoute = AppRoutes.createAccount;
      }
    }
  }

  // ✅ Step 6: Run app
  runApp(
    localizationAvailable
        ? EasyLocalization(
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('ar', 'EG'),
              Locale('he', 'IL'),
            ],
            path: 'assets/translations',
            fallbackLocale: const Locale('en', 'US'),
            startLocale: startLocale,
            child: MyApp(initialRoute: initialRoute),
          )
        : MyApp(initialRoute: initialRoute),
  );
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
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

          // ✅ If localization available, use it. Otherwise fallback cleanly.
          localizationsDelegates:
              EasyLocalization.of(context)?.delegates ?? const [],
          supportedLocales:
              EasyLocalization.of(context)?.supportedLocales ??
              const [Locale('en', 'US')],
          locale:
              EasyLocalization.of(context)?.locale ?? const Locale('en', 'US'),

          // ✅ Global error handler to avoid red error screens
          builder: (context, widget) {
            ErrorWidget.builder = (FlutterErrorDetails details) {
              developer.log(
                "Flutter UI error: ${details.exceptionAsString()}",
                name: "FlutterError",
                error: details.exception,
                stackTrace: details.stack,
              );
              return Material(
                color: Colors.white,
                child: Center(
                  child: Text(
                    'Something went wrong.\nPlease restart the app.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
              );
            };
            return widget!;
          },
        );
      },
    );
  }
}
