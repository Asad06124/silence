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
  String? _lastUserId;
 bool _isLoggingOut = false;

  final Map<String, int> _countryPhoneLength = {
    '1': 10,
    '92': 10,
    '44': 10,
    '91': 10,
    '972':9,
  
  };

  @override
  void onInit() {
    super.onInit();
    _initializeFcm();
    _listenForAuthChanges();
   

    // ✅ Attach lifecycle observer if user already signed in
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _lastUserId = user.uid;
      userStatusService.setOnline(user.uid, true);
      userStatusService.attachLifecycleObserver(user.uid);
    }

    developer.log('AuthController initialized', name: 'AuthController');
  }

  void _listenForAuthChanges() {
  FirebaseAuth.instance.authStateChanges().listen((user) async {
    if (_isLoggingOut) {
      developer.log('⏳ Skipping status update during logout', name: 'AuthController');
      return;
    }

    if (user == null) {
      if (_lastUserId != null) {
        try {
          await userStatusService.setOnline(_lastUserId!, false);
          developer.log('Previous user $_lastUserId set offline', name: 'AuthController');
        } catch (e) {
          developer.log('❌ Error setting status offline after signOut: $e', name: 'AuthController');
        }
        userStatusService.detachLifecycleObserver();
        _lastUserId = null;
      }
    } else {
      _lastUserId = user.uid;
      await userStatusService.setOnline(user.uid, true);
      userStatusService.attachLifecycleObserver(user.uid);
      developer.log('User ${user.uid} set online', name: 'AuthController');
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
        developer.log('Notification permissions granted', name: 'AuthController');
      } else {
        developer.log('Notification permissions denied', name: 'AuthController');
      }

      authService.listenForTokenRefresh();

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _lastUserId = user.uid;
        await authService.updateFcmToken(user.uid);
        await _updateUserStatusWithRetry(user.uid);
      }

      developer.log('FCM initialized', name: 'AuthController');
    } catch (e) {
      developer.log('Error initializing FCM: $e', name: 'AuthController');
      Get.snackbar('Error', 'Failed to initialize notifications: $e', duration: const Duration(seconds: 5));
    }
  }

  void setCountry(String code, String flag) {
    selectedCountryCode.value = code;
    selectedCountryFlag.value = flag;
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

    // ✅ Give UI time to show loading indicator before navigating
    await Future.delayed(const Duration(milliseconds: 300));
    Get.toNamed('/otp');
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
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null && data['isOnline'] == true && data['lastSeen'] != null) return;
      } catch (_) {}
      if (attempt < retries) await Future.delayed(Duration(milliseconds: delayMs));
    }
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
        await _updateUserStatusWithRetry(user.uid);
        await authService.updateFcmToken(user.uid);
        await handlePostLoginNavigation();
      }
      developer.log('OTP verified successfully', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to verify OTP: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) otpDigits[i] = '';
  }

  void resetState() {
    phoneNumber.value = '';
    clearOtp();
    resendSeconds.value = 0;
    selectedCountryCode.value = '1';
    selectedCountryFlag.value = '🇺🇸';
    isLoading.value = false;
  }

  Future<void> handlePostLoginNavigation() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    Get.offAllNamed('/login');
    return;
  }

  // ✅ Always show Create Account screen after login
  Get.offAllNamed('/createAccount');
}

 
Future<void> logout() async {
  _isLoggingOut = true; // ✅ block status updates during logout

  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final uid = user.uid;

    try {
      await userStatusService.setOnline(uid, false);
      developer.log('✅ User $uid set offline before logout', name: 'AuthController');
    } catch (e) {
      developer.log('❌ Failed to set user offline before logout: $e', name: 'AuthController');
    }

    userStatusService.detachLifecycleObserver();
    
  }

  await FirebaseAuth.instance.signOut();

  resetState();
  Get.offAllNamed('/login');

  _isLoggingOut = false; // ✅ allow future updates
  Get.reset(); // clears all controllers except permanent ones

}




  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
