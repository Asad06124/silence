// lib/core/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _verificationId;
  int? _resendToken;

  // Public getters
  String? get verificationId => _verificationId;
  int? get resendToken => _resendToken;

  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar('Error', e.message ?? 'Verification failed', duration: const Duration(seconds: 5));
          developer.log('Verification failed: ${e.message}', name: 'AuthService');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          Get.toNamed('/otp', arguments: {'verificationId': verificationId});
          developer.log('OTP sent: verificationId=$verificationId', name: 'AuthService');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          developer.log('Auto retrieval timeout: verificationId=$verificationId', name: 'AuthService');
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to send OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Error sending OTP: $e', name: 'AuthService');
    }
  }

  Future<void> resendOtp(String phoneNumber) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar('Error', e.message ?? 'Verification failed', duration: const Duration(seconds: 5));
          developer.log('Verification failed: ${e.message}', name: 'AuthService');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          Get.snackbar('Success', 'OTP resent successfully', duration: const Duration(seconds: 5));
          developer.log('OTP resent: verificationId=$verificationId', name: 'AuthService');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          developer.log('Auto retrieval timeout: verificationId=$verificationId', name: 'AuthService');
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to resend OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Error resending OTP: $e', name: 'AuthService');
    }
  }

  Future<void> verifyOtp(String otp) async {
    if (_verificationId == null) {
      Get.snackbar('Error', 'No verification ID found', duration: const Duration(seconds: 5));
      developer.log('No verification ID found', name: 'AuthService');
      return;
    }
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      await _signInWithCredential(credential);
    } catch (e) {
      Get.snackbar('Error', 'Invalid OTP: $e', duration: const Duration(seconds: 5));
      developer.log('Invalid OTP: $e', name: 'AuthService');
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        Get.toNamed('/createAccount');
        developer.log('Sign-in successful: uid=${userCredential.user!.uid}', name: 'AuthService');
      }
    } catch (e) {
      Get.snackbar('Error', 'Sign-in failed: $e', duration: const Duration(seconds: 5));
      developer.log('Sign-in failed: $e', name: 'AuthService');
    }
  }
}