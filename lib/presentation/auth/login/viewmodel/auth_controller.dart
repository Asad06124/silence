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
    // Normalize input: remove spaces, dashes, non-digit characters except leading '+'
    String cleanedNumber = number.replaceAll(RegExp(r'[\s-]+'), '').replaceAll(RegExp(r'[^+\d]'), '');
    developer.log('Raw input number: $number, cleaned: $cleanedNumber', name: 'AuthController');
    
    // Ensure the number starts with the correct country code
    if (!cleanedNumber.startsWith('+')) {
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber;
    } else if (!cleanedNumber.startsWith('+${selectedCountryCode.value}')) {
      // Replace incorrect country code with the selected one
      cleanedNumber = '+' + selectedCountryCode.value + cleanedNumber.replaceAll(RegExp(r'^\+\d+'), '');
    }
    phoneNumber.value = cleanedNumber;
    developer.log('Phone number set: $cleanedNumber', name: 'AuthController');
  }

  bool _validatePhoneNumber(String number) {
    if (number.isEmpty) {
      Get.snackbar('Error', 'Please enter a phone number', duration: const Duration(seconds: 5));
      developer.log('Validation failed: empty phone number', name: 'AuthController');
      return false;
    }

    // Extract digits after the country code using the selected country code
    String countryCode = selectedCountryCode.value;
    String regexPattern = r'^\+' + RegExp.escape(countryCode);
    String digits = number.replaceAll(RegExp(regexPattern), '');
    developer.log('Validating: number=$number, countryCode=$countryCode, regex=$regexPattern, digits=$digits', name: 'AuthController');

    int? expectedLength = _countryPhoneLength[countryCode];
    if (expectedLength == null) {
      Get.snackbar('Error', 'Unsupported country code: +$countryCode', duration: const Duration(seconds: 5));
      developer.log('Validation failed: unsupported country code +$countryCode', name: 'AuthController');
      return false;
    }

    if (digits.length != expectedLength) {
      Get.snackbar('Error', 'Phone number must be $expectedLength digits for +$countryCode', duration: const Duration(seconds: 5));
      developer.log('Validation failed: digits.length=${digits.length}, expected=$expectedLength', name: 'AuthController');
      return false;
    }

    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      Get.snackbar('Error', 'Phone number must contain only digits', duration: const Duration(seconds: 5));
      developer.log('Validation failed: non-digit characters in $digits', name: 'AuthController');
      return false;
    }

    developer.log('Validation passed: $number', name: 'AuthController');
    return true;
  }

  Future<void> sendOtp() async {
    if (!_validatePhoneNumber(phoneNumber.value)) {
      return;
    }

    isLoading.value = true;
    try {
      await authService.sendOtp(phoneNumber.value);
      startResendTimer();
      developer.log('OTP sent for: ${phoneNumber.value}', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Error sending OTP: $e', name: 'AuthController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (resendSeconds.value > 0) return;
    if (!_validatePhoneNumber(phoneNumber.value)) {
      return;
    }

    isLoading.value = true;
    try {
      await authService.resendOtp(phoneNumber.value);
      startResendTimer();
      Get.snackbar('Success', 'OTP resent successfully', duration: const Duration(seconds: 5));
      developer.log('OTP resent for: ${phoneNumber.value}', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to resend OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Error resending OTP: $e', name: 'AuthController');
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
    if (index >= 0 && index < otpDigits.length) {
      otpDigits[index] = value;
      developer.log('OTP digit set: index=$index, value=$value', name: 'AuthController');
    }
  }

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter a 6-digit OTP', duration: const Duration(seconds: 5));
      return;
    }

    isLoading.value = true;
    try {
      await authService.verifyOtp(otp);
      developer.log('OTP verified successfully', name: 'AuthController');
    } catch (e) {
      Get.snackbar('Error', 'Failed to verify OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Error verifying OTP: $e', name: 'AuthController');
    } finally {
      isLoading.value = false;
    }
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
    developer.log('OTP cleared', name: 'AuthController');
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed('/login');
    developer.log('User logged out', name: 'AuthController');
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}