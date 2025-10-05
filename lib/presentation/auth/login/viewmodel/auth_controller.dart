// lib/presentation/auth/viewmodel/auth_controller.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:silence/core/services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService authService = Get.put(AuthService(), permanent: true);

  final RxString phoneNumber = ''.obs;
  final RxList<String> otpDigits = List.generate(6, (_) => '').obs;
  final RxBool isLoading = false.obs;
  final RxString selectedCountryCode = '1'.obs; // Default to +1
  final RxString selectedCountryFlag = 'assets/icons/us_flag.svg'.obs; // Default flag

  void setCountry(String countryCode, String flagAsset) {
    selectedCountryCode.value = countryCode;
    selectedCountryFlag.value = flagAsset;
  }

  void setPhoneNumber(String number) {
    phoneNumber.value = number;
  }

  Future<void> sendOtp() async {
    if (phoneNumber.value.isEmpty) {
      Get.snackbar('Error', 'Please enter phone number');
      return;
    }
    isLoading.value = true;
    await authService.sendOtp(phoneNumber.value);
    isLoading.value = false;
  }

  Future<void> resendOtp() async {
    if (phoneNumber.value.isEmpty) {
      Get.snackbar('Error', 'Phone number not found for resend');
      return;
    }
    isLoading.value = true;
    await authService.resendOtp(phoneNumber.value);
    isLoading.value = false;
  }

  void setOtpDigit(int index, String value) {
    otpDigits[index] = value;
  }

  Future<void> verifyOtp() async {
    final otp = otpDigits.join();
    if (otp.length != 6) {
      Get.snackbar('Error', 'Please enter complete OTP');
      return;
    }
    isLoading.value = true;
    await authService.verifyOtp(otp);
    isLoading.value = false;
  }

  void clearOtp() {
    for (int i = 0; i < 6; i++) {
      otpDigits[i] = '';
    }
  }
  // lib/presentation/auth/viewmodel/auth_controller.dart
Future<void> logout() async {
  await FirebaseAuth.instance.signOut();
  Get.offAllNamed('/login'); // Navigate to login screen
}
}