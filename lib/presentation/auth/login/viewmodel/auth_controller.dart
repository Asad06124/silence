import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:silence/core/services/auth_service.dart';

class AuthController extends GetxController {
  /// Firebase + service dependencies
  final AuthService authService = Get.put(AuthService(), permanent: true);

  /// Observables
  final RxString phoneNumber = ''.obs;
  final RxList<String> otpDigits = List.generate(6, (_) => '').obs;
  final RxBool isLoading = false.obs;
  final RxInt resendSeconds = 0.obs; // countdown for resend OTP

  /// Country selection (default: USA)
  final RxString selectedCountryCode = '1'.obs;
  final RxString selectedCountryFlag = '🇺🇸'.obs;

  Timer? _resendTimer;

  // --------------------------
  // COUNTRY & PHONE MANAGEMENT
  // --------------------------
  void setCountry(String code, String flag) {
    selectedCountryCode.value = code;
    selectedCountryFlag.value = flag;
  }

  void setPhoneNumber(String number) {
    phoneNumber.value = number;
  }

  // --------------------------
  // OTP LOGIC
  // --------------------------
  Future<void> sendOtp() async {
    if (phoneNumber.value.isEmpty) {
      Get.snackbar('Error', 'Please enter phone number');
      return;
    }

    isLoading.value = true;
    try {
      await authService.sendOtp(phoneNumber.value);
      startResendTimer(); // start timer right after sending OTP
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (resendSeconds.value > 0) return; // prevent spam clicks
    if (phoneNumber.value.isEmpty) {
      Get.snackbar('Error', 'Phone number not found');
      return;
    }

    isLoading.value = true;
    try {
      await authService.resendOtp(phoneNumber.value);
      startResendTimer();
      Get.snackbar('Success', 'OTP resent successfully');
    } catch (e) {
      Get.snackbar('Error', e.toString());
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
    }
  }

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter complete OTP');
      return;
    }

    isLoading.value = true;
    try {
      await authService.verifyOtp(otp);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
  }

  // --------------------------
  // AUTH STATE
  // --------------------------
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
