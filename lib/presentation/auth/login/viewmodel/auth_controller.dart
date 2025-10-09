// lib/presentation/auth/login/viewmodel/auth_controller.dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:silence/core/services/auth_service.dart';
import 'dart:developer' as developer;

class AuthController extends GetxController {
  final AuthService authService = Get.put(AuthService(), permanent: true);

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

  // Extract only digits (remove + and non-numeric chars)
  String digitsOnly = number.replaceAll(RegExp(r'[^0-9]'), '');

  // Remove the country code digits only once from the start (if present)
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
      clearOtp(); // clear any previous OTP before sending new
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

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter a 6-digit OTP');
      return;
    }

    isLoading.value = true;
    try {
      await authService.verifyOtp(otp);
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

  /// ✅ Completely reset controller data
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
    await FirebaseAuth.instance.signOut();
    resetState(); // clear old data
    Get.offAllNamed('/login');
    developer.log('User logged out and state cleared', name: 'AuthController');
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
