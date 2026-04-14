import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silence/core/routes/app_routes.dart';
import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/user_status_service.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';

class AuthController extends GetxController {
  final AuthService authService = Get.find<AuthService>();
  final UserStatusService userStatusService = Get.find<UserStatusService>();
  final Logger logger = Logger();

  final RxString phoneNumber = ''.obs;
  final RxList<String> otpDigits = List.generate(6, (_) => '').obs;
  final RxBool isLoading = false.obs;
  final RxInt resendSeconds = 0.obs;
  final RxString selectedCountryCode = '1'.obs;
  final RxString selectedCountryFlag = '🇺🇸'.obs;

  Timer? _resendTimer;
  String? _lastUserId;
  bool _isLoggingOut = false;

  final Map<String, int> _countryPhoneLength = {
    '1': 10,
    '92': 10,
    '44': 10,
    '91': 10,
    '972': 9,
  };

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
  }

  Future<void> handlePostLoginNavigation() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      final isProfileCompleted = data?['isProfileCompleted'] is bool
          ? data!['isProfileCompleted'] as bool
          : false;

      await prefs.setBool('isProfileCompleted_${user.uid}', isProfileCompleted);
      Get.offAllNamed(
        isProfileCompleted ? AppRoutes.navigationbar : AppRoutes.createAccount,
      );
    } catch (e, s) {
      logger.e(
        'AuthController: handlePostLoginNavigation failed',
        error: e,
        stackTrace: s,
      );
      Get.offAllNamed(AppRoutes.createAccount);
    }
  }

  Future<void> logout() async {
    _isLoggingOut = true;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await userStatusService.setOnline(user.uid, false);
        userStatusService.detachLifecycleObserver();
        _lastUserId = null;
      } catch (e, s) {
        logger.e(
          'AuthController: Error setting status offline during logout',
          error: e,
          stackTrace: s,
        );
      }
    }

    try {
      //StatusController
      // Cancel all active stream subscriptions
      Get.delete<ChatController>(force: true);
      //Get.delete<ProfileController>(force: true);
      // Get.delete<TranslationController>(force: true);
      Get.delete<StatusController>(force: true);

      // Add any other controllers that listen to Firestore

      await FirebaseAuth.instance.signOut();
    } catch (e, s) {
      logger.e('AuthController: Error signing out', error: e, stackTrace: s);
    }

    resetState();

    // Delay navigation slightly to ensure cleanup completes
    await Future.delayed(const Duration(milliseconds: 100));
    Get.offAllNamed(AppRoutes.login);

    _isLoggingOut = false;
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    _initializeFcm();
    _listenForAuthChanges();
    logger.i('AuthController: Initialized');
  }

  Future<void> resendOtp() async {
    if (resendSeconds.value > 0) return;
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    logger.i('AuthController: Resending OTP for ${phoneNumber.value}');
    try {
      await authService.resendOtp(phoneNumber.value);
      if (FirebaseAuth.instance.currentUser != null) {
        await handlePostLoginNavigation();
      } else if (authService.verificationId != null &&
          Get.currentRoute != AppRoutes.otp) {
        Get.toNamed(AppRoutes.otp);
      }
      startResendTimer();
    } catch (e, s) {
      logger.e('AuthController: Failed to resend OTP', error: e, stackTrace: s);
      Get.snackbar(
        easy.tr('error'),
        easy.tr('failed_resend_otp', args: [e.toString()]),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void resetState() {
    phoneNumber.value = '';
    clearOtp();
    resendSeconds.value = 0;
    selectedCountryCode.value = '1';
    selectedCountryFlag.value = '🇺🇸';
    isLoading.value = false;
  }

  Future<void> sendOtp() async {
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    logger.i('AuthController: Sending OTP for ${phoneNumber.value}');
    try {
      clearOtp();
      await authService.sendOtp(phoneNumber.value);
      if (FirebaseAuth.instance.currentUser != null) {
        await handlePostLoginNavigation();
      } else if (authService.verificationId != null &&
          Get.currentRoute != AppRoutes.otp) {
        Get.toNamed(AppRoutes.otp);
      }
      startResendTimer();
    } catch (e, s) {
      logger.e('AuthController: Failed to send OTP', error: e, stackTrace: s);
      Get.snackbar(
        easy.tr('error'),
        easy.tr('failed_send_otp', args: [e.toString()]),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setCountry(String code, String flag) {
    selectedCountryCode.value = code;
    selectedCountryFlag.value = flag;
    logger.i('AuthController: Country set - Code: $code, Flag: $flag');
  }

  void setOtpDigit(int index, String value) {
    if (index >= 0 && index < otpDigits.length) {
      otpDigits[index] = value;
    }
  }

  void setPhoneNumber(String number) {
    String cleanedNumber = number
        .replaceAll(RegExp(r'[\s-]+'), '')
        .replaceAll(RegExp(r'[^+\d]'), '');
    if (!cleanedNumber.startsWith('+')) {
      cleanedNumber = '+${selectedCountryCode.value}$cleanedNumber';
    } else if (!cleanedNumber.startsWith('+${selectedCountryCode.value}')) {
      cleanedNumber =
          '+${selectedCountryCode.value}${cleanedNumber.replaceAll(RegExp(r'^\+\d+'), '')}';
    }
    phoneNumber.value = cleanedNumber;
    logger.i('AuthController: Phone number set - $cleanedNumber');
  }

  void startResendTimer([int seconds = 30]) {
    resendSeconds.value = seconds;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value > 0) {
        resendSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar(easy.tr('error'), easy.tr('enter_6_digit_otp'));
      return;
    }

    isLoading.value = true;
    try {
      await authService.verifyOtp(otp);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _updateUserStatusWithRetry(user.uid);
        await authService.updateFcmToken(user.uid);
        await handlePostLoginNavigation();
      }
    } catch (e) {
      Get.snackbar(
        easy.tr('error'),
        easy.tr('invalid_otp', args: [e.toString()]),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _initializeFcm() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        logger.i('AuthController: Notification permissions granted');
      } else {
        logger.w('AuthController: Notification permissions denied');
      }

      authService.listenForTokenRefresh();
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _lastUserId = user.uid;
        await authService.updateFcmToken(user.uid);
        await _updateUserStatusWithRetry(user.uid);
      }
      logger.i('AuthController: FCM initialized');
    } catch (e, s) {
      logger.e(
        'AuthController: Error initializing FCM',
        error: e,
        stackTrace: s,
      );
      Get.snackbar(
        easy.tr('error'),
        easy.tr('failed_initialize_notifications', args: [e.toString()]),
        duration: const Duration(seconds: 5),
      );
    }
  }

  void _listenForAuthChanges() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (_isLoggingOut) {
        logger.i('AuthController: Skipping status update during logout');
        return;
      }

      if (user == null) {
        if (_lastUserId != null) {
          // Skip if logout already handled status
          logger.i(
            'AuthController: Skipping status update for $_lastUserId, already handled',
          );
          _lastUserId = null;
          return;
        }
      } else {
        _lastUserId = user.uid;
        await userStatusService.setOnline(user.uid, true);
        userStatusService.attachLifecycleObserver(user.uid);
        logger.i('AuthController: User ${user.uid} set online');

        final currentRoute = Get.currentRoute;
        if (currentRoute == AppRoutes.login || currentRoute == AppRoutes.otp) {
          logger.i(
            'AuthController: Auth state changed while on auth route, navigating post-login',
          );
          try {
            await handlePostLoginNavigation();
          } catch (e, s) {
            logger.e(
              'AuthController: Post-login navigation failed',
              error: e,
              stackTrace: s,
            );
          }
        }
      }
    });
  }

  Future<void> _updateUserStatusWithRetry(
    String uid, {
    int retries = 3,
    int delayMs = 500,
  }) async {
    for (int attempt = 1; attempt <= retries; attempt++) {
      try {
        await userStatusService.setOnline(uid, true);
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final data = doc.data();
        if (data != null &&
            data['isOnline'] == true &&
            data['lastSeen'] != null)
          return;
      } catch (_) {}
      if (attempt < retries) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
  }

  bool _validatePhoneNumber(String number) {
    if (number.isEmpty) {
      Get.snackbar(easy.tr('error'), easy.tr('enter_phone_number'));
      logger.w('AuthController: Phone number empty');
      return false;
    }

    final countryCode = selectedCountryCode.value;
    final expectedLength = _countryPhoneLength[countryCode] ?? 10;

    String digitsOnly = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.startsWith(countryCode)) {
      digitsOnly = digitsOnly.substring(countryCode.length);
    }

    if (digitsOnly.length != expectedLength) {
      Get.snackbar(
        easy.tr('error'),
        easy.tr(
          'invalid_phone_length',
          args: [expectedLength.toString(), countryCode],
        ),
      );
      logger.w(
        'AuthController: Invalid phone number length for +$countryCode: ${digitsOnly.length}',
      );
      return false;
    }

    return true;
  }
}
