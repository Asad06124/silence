import 'dart:async';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:silence/core/services/auth_service.dart';
import 'package:silence/core/services/user_status_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;

class AuthController extends GetxController {
  final AuthService authService = Get.put(AuthService(), permanent: true);
  final UserStatusService userStatusService = Get.find<UserStatusService>();

  final RxString phoneNumber = ''.obs;
  final RxList<String> otpDigits = List.generate(6, (_) => '').obs;
  final RxBool isLoading = false.obs;
  final RxInt resendSeconds = 0.obs;
  final RxString selectedCountryCode = '1'.obs;
  final RxString selectedCountryFlag = '🇺🇸'.obs;

  Timer? _resendTimer;

  final Map<String, int> _countryPhoneLength = {
    '1': 10,  // USA
    '92': 10, // Pakistan
    '44': 10, // UK
    '91': 10, // India
  };

  @override
  void onInit() {
    super.onInit();
    _initializeFcm();
    developer.log('AuthController initialized', name: 'AuthController');
  }

  Future<void> _initializeFcm() async {
    try {
      // Request notification permissions (required for iOS, optional for Android)
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        developer.log('Notification permissions granted', name: 'AuthController');
      } else {
        developer.log('Notification permissions denied', name: 'AuthController');
      }
      // Start listening for FCM token refresh
      authService.listenForTokenRefresh();
      // Update FCM token for already-signed-in user
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await authService.updateFcmToken(user.uid);
        // Ensure status is updated on init for already-signed-in user
        await _updateUserStatusWithRetry(user.uid);
      }
      developer.log('FCM initialized and token refresh listener started', name: 'AuthController');
    } catch (e) {
      developer.log('Error initializing FCM: $e', name: 'AuthController');
      Get.snackbar('Error', 'Failed to initialize notifications: $e', duration: const Duration(seconds: 5));
    }
  }

  void setCountry(String code, String flag) {
    selectedCountryCode.value = code;
    selectedCountryFlag.value = flag;
    developer.log('Country set: code=$code, flag=$flag', name: 'AuthController');
  }

  void setPhoneNumber(String number) {
    String cleanedNumber = number.replaceAll(RegExp(r'[\s-]+'), '').replaceAll(RegExp(r'[^+\d]'), '');
    if (!cleanedNumber.startsWith('+')) {
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber;
    } else if (!cleanedNumber.startsWith('+${selectedCountryCode.value}')) {
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber.replaceAll(RegExp(r'^\+\d+'), '');
    }
    phoneNumber.value = cleanedNumber;
  }

  bool _validatePhoneNumber(String number) {
    if (number.isEmpty) {
      Get.snackbar('Error', 'Please enter a phone number');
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
      return false;
    }

    return true;
  }

  Future<void> sendOtp() async {
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    try {
      clearOtp();
      await authService.sendOtp(phoneNumber.value);
      startResendTimer();
      developer.log('OTP sent for: ${phoneNumber.value}', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send OTP: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (resendSeconds.value > 0) return;
    if (!_validatePhoneNumber(phoneNumber.value)) return;

    isLoading.value = true;
    try {
      await authService.resendOtp(phoneNumber.value);
      startResendTimer();
      Get.snackbar('Success', 'OTP resent successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to resend OTP: $e');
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
  }

  void setOtpDigit(int index, String value) {
    if (index >= 0 && index < otpDigits.length) otpDigits[index] = value;
  }

 Future<void> _updateUserStatusWithRetry(String uid, {int retries = 3, int delayMs = 500}) async {
    for (int attempt = 1; attempt <= retries; attempt++) {
      try {
        await userStatusService.setOnline(uid, true);
        // Verify the write
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null && data['isOnline'] == true && data['lastSeen'] != null) {
          developer.log('Status verified: uid=$uid, isOnline=true, lastSeen=${data['lastSeen']}', name: 'AuthController');
          return;
        } else {
          developer.log('Status verification failed: uid=$uid, data=$data', name: 'AuthController');
        }
      } catch (e) {
        developer.log('Status update attempt $attempt failed: $e', name: 'AuthController');
      }
      if (attempt < retries) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
    Get.snackbar('Warning', 'Failed to update online status after $retries attempts');
  }
  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter a 6-digit OTP');
      return;
    }

    isLoading.value = true;
    try {
      await authService.verifyOtp(otp);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Force status update after OTP verification
        await _updateUserStatusWithRetry(user.uid);
        // Update FCM token
        await authService.updateFcmToken(user.uid);
      }
      developer.log('OTP verified successfully', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to verify OTP: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
  }

  void resetState() {
    phoneNumber.value = '';
    clearOtp();
    resendSeconds.value = 0;
    selectedCountryCode.value = '1';
    selectedCountryFlag.value = '🇺🇸';
    isLoading.value = false;
    developer.log('AuthController reset', name: 'AuthController');
  }

  Future<void> logout() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await userStatusService.updateStatusOnAppStateChange(user.uid, AppLifecycleState.detached);
    }
    await FirebaseAuth.instance.signOut();
    resetState();
    Get.offAllNamed('/login');
    developer.log('User logged out and state cleared', name: 'AuthController');
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}