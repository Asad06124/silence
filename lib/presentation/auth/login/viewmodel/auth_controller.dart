import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/user_status_service.dart';
import 'package:silence/core/routes/app_routes.dart';
import 'dart:async';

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

  @override
  void onInit() {
    super.onInit();
    _initializeFcm();
    _listenForAuthChanges();
    logger.i('AuthController: Initialized');
  }

  void _listenForAuthChanges() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (_isLoggingOut) {
        logger.i('AuthController: Skipping status update during logout');
        return;
      }

      if (user == null) {
        if (_lastUserId != null) {
          try {
            await userStatusService.setOnline(_lastUserId!, false);
            logger.i('AuthController: Previous user $_lastUserId set offline');
          } catch (e, s) {
            logger.e('AuthController: Error setting status offline after signOut', error: e, stackTrace: s);
          }
          userStatusService.detachLifecycleObserver();
          _lastUserId = null;
        }
      } else {
        _lastUserId = user.uid;
        await userStatusService.setOnline(user.uid, true);
        userStatusService.attachLifecycleObserver(user.uid);
        logger.i('AuthController: User ${user.uid} set online');
      }
    });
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
      logger.e('AuthController: Error initializing FCM', error: e, stackTrace: s);
      Get.snackbar('Error', 'Failed to initialize notifications: $e', duration: const Duration(seconds: 5));
    }
  }

  void setCountry(String code, String flag) {
    selectedCountryCode.value = code;
    selectedCountryFlag.value = flag;
    logger.i('AuthController: Country set - Code: $code, Flag: $flag');
  }

  void setPhoneNumber(String number) {
    String cleanedNumber = number.replaceAll(RegExp(r'[\s-]+'), '').replaceAll(RegExp(r'[^+\d]'), '');
    if (!cleanedNumber.startsWith('+')) {
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber;
    } else if (!cleanedNumber.startsWith('+${selectedCountryCode.value}')) {
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber.replaceAll(RegExp(r'^\+\d+'), '');
    }
    phoneNumber.value = cleanedNumber;
    logger.i('AuthController: Phone number set - $cleanedNumber');
  }

  bool _validatePhoneNumber(String number) {
    if (number.isEmpty) {
      Get.snackbar('Error', 'Please enter a phone number');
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
      Get.snackbar('Error', 'Phone number must be $expectedLength digits for +$countryCode');
      logger.w('AuthController: Invalid phone number length for +$countryCode: ${digitsOnly.length}');
      return false;
    }

    return true;
  }

  Future<void> sendOtp() async {
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    logger.i('AuthController: Sending OTP for ${phoneNumber.value}');
    try {
      clearOtp();
      await authService.sendOtp(phoneNumber.value);
      startResendTimer();
    } catch (e, s) {
      logger.e('AuthController: Failed to send OTP', error: e, stackTrace: s);
      Get.snackbar('Error', 'Failed to send OTP: $e', duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (resendSeconds.value > 0) return;
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    logger.i('AuthController: Resending OTP for ${phoneNumber.value}');
    try {
      await authService.resendOtp(phoneNumber.value);
      startResendTimer();
    } catch (e, s) {
      logger.e('AuthController: Failed to resend OTP', error: e, stackTrace: s);
      Get.snackbar('Error', 'Failed to resend OTP: $e', duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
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
    logger.i('AuthController: Resend timer started, seconds: $seconds');
  }

  void setOtpDigit(int index, String value) {
    if (index >= 0 && index < otpDigits.length) {
      otpDigits[index] = value;
      logger.i('AuthController: OTP digit set at index $index: $value');
    }
  }

  Future<void> _updateUserStatusWithRetry(String uid, {int retries = 3, int delayMs = 500}) async {
    for (int attempt = 1; attempt <= retries; attempt++) {
      try {
        await userStatusService.setOnline(uid, true);
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null && data['isOnline'] == true && data['lastSeen'] != null) {
          logger.i('AuthController: User status updated for uid=$uid');
          return;
        }
      } catch (e, s) {
        logger.e('AuthController: Error updating user status', error: e, stackTrace: s);
      }
      if (attempt < retries) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
    logger.w('AuthController: Failed to update user status after $retries attempts');
  }

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter a 6-digit OTP');
      logger.w('AuthController: Invalid OTP length: ${otp.length}');
      return;
    }

    isLoading.value = true;
    logger.i('AuthController: Verifying OTP: $otp');
    try {
      await authService.verifyOtp(otp);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _updateUserStatusWithRetry(user.uid);
        await authService.updateFcmToken(user.uid);
        await handlePostLoginNavigation();
        logger.i('AuthController: OTP verified successfully');
      }
    } catch (e, s) {
      logger.e('AuthController: Failed to verify OTP', error: e, stackTrace: s);
      Get.snackbar('Error', 'Invalid OTP: $e', duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
    logger.i('AuthController: OTP cleared');
  }

  void resetState() {
    phoneNumber.value = '';
    clearOtp();
    resendSeconds.value = 0;
    selectedCountryCode.value = '1';
    selectedCountryFlag.value = '🇺🇸';
    isLoading.value = false;
    logger.i('AuthController: State reset');
  }

  Future<void> handlePostLoginNavigation() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      logger.w('AuthController: No user found after login');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final data = doc.data();
    final isProfileCompleted = data?['isProfileCompleted'] is bool ? data!['isProfileCompleted'] as bool : false;

    await prefs.setBool('isProfileCompleted_${user.uid}', isProfileCompleted);
    logger.i('AuthController: isProfileCompleted: $isProfileCompleted');

    Get.offAllNamed(isProfileCompleted ? AppRoutes.navigationbar : AppRoutes.createAccount);
    logger.i('AuthController: Navigated to ${isProfileCompleted ? 'navigationbar' : 'createAccount'}');
  }

  Future<void> logout() async {
    _isLoggingOut = true;
    logger.i('AuthController: Logging out');

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await userStatusService.setOnline(user.uid, false);
        logger.i('AuthController: User ${user.uid} set offline');
      } catch (e, s) {
        logger.e('AuthController: Failed to set user offline', error: e, stackTrace: s);
      }
      userStatusService.detachLifecycleObserver();
    }

    await FirebaseAuth.instance.signOut(); // Fixed: Use FirebaseAuth.instance instead of _auth
    resetState();
    Get.offAllNamed(AppRoutes.login);
    Get.delete<AuthController>();
    Get.put(AuthController());
    logger.i('AuthController: Logged out and reinitialized');

    _isLoggingOut = false;
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
    logger.i('AuthController: Closed');
  }
}