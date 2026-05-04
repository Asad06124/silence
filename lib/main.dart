import 'dart:developer' as developer;

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silence/core/bindings/app_binding.dart';
import 'package:silence/core/routes/app_pages.dart';
import 'package:silence/core/routes/app_routes.dart';
import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/notifications_service.dart';
import 'package:silence/core/services/permission_manager.dart';
import 'package:silence/core/theme/theme.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/contacts/viewmodel/invite_controller.dart';
import 'package:silence/presentation/language/viewmodel/language_controller.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'firebase_options.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  developer.log(
    'Handling background message: ${message.messageId}',
    name: 'FirebaseMessaging',
  );
}

Future<void> main() async {
  debugPrint('Start main: ${DateTime.now()}');
  WidgetsFlutterBinding.ensureInitialized();

  // Localization
  bool localizationAvailable = true;
  Locale startLocale = const Locale('en', 'US');
  try {
    await EasyLocalization.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language');
    if (savedLang != null && savedLang.contains('_')) {
      final parts = savedLang.split('_');
      startLocale = Locale(parts[0], parts[1]);
    }

    // ✅ ADD THIS TIMEAGO SECTION HERE
    timeago.setLocaleMessages('en', timeago.EnMessages());
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    timeago.setLocaleMessages('he', timeago.HeMessages());
  } catch (e, s) {
    localizationAvailable = false;
    developer.log(
      "⚠️ Localization disabled: $e",
      name: "Localization",
      error: e,
      stackTrace: s,
    );
  }
  debugPrint('End localization: ${DateTime.now()}');

  // Firebase (defer heavy init if possible)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check is configured for mobile attestation here; Chrome should skip it
  // unless a web recaptcha key is added and wired separately.
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      androidProvider: kReleaseMode
          ? AndroidProvider.playIntegrity
          : AndroidProvider.debug,
      appleProvider: kReleaseMode
          ? AppleProvider.appAttest
          : AppleProvider.debug,
    );
  }

  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  debugPrint('End Firebase init: ${DateTime.now()}');

  // Minimal services to start
  await GetStorage.init();
  Get.put(AuthService(), permanent: true);
  Get.put(LanguageController());
  Get.put(PermissionManager(), permanent: true);
  debugPrint('End services: ${DateTime.now()}');

  // Defer notification and other controllers to after UI render
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    Get.lazyPut(() => NotificationService(), fenix: true);
    Get.lazyPut(() => StatusController());
    Get.lazyPut(() => InboxController());
    Get.lazyPut(() => ContactsController());
    Get.lazyPut(() => InviteController());
    debugPrint('End deferred services: ${DateTime.now()}');
  });

  // UI setup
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
  debugPrint('End UI setup: ${DateTime.now()}');

  // Run app
  debugPrint('Before runApp: ${DateTime.now()}');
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
            child: MyApp(initialRoute: AppRoutes.splash),
          )
        : MyApp(initialRoute: AppRoutes.splash),
  );
  debugPrint('After runApp: ${DateTime.now()}');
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
          localizationsDelegates:
              EasyLocalization.of(context)?.delegates ?? const [],
          supportedLocales:
              EasyLocalization.of(context)?.supportedLocales ??
              const [Locale('en', 'US')],
          locale:
              EasyLocalization.of(context)?.locale ?? const Locale('en', 'US'),
          builder: (context, widget) {
            ErrorWidget.builder = (FlutterErrorDetails details) {
              developer.log(
                "Flutter UI error: ${details.exceptionAsString()}",
                name: "FlutterError",
                error: details.exception,
                stackTrace: details.stack,
              );
              return const Material(
                color: Colors.white,
                child: Center(
                  child: Text(
                    'Something went wrong.\nPlease restart the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red, fontSize: 16),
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
