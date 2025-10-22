
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

import 'package:silence/presentation/auth/login/viewmodel/auth_controller.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  String? _verificationId;
  int? _resendToken;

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
        developer.log('OTP sent: verificationId=$verificationId', name: 'AuthService');
        // ❌ No navigation here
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
        await _storeFcmToken(userCredential.user!.uid);
        Get.toNamed('/createAccount');
        developer.log('Sign-in successful: uid=${userCredential.user!.uid}', name: 'AuthService');
      }
    } catch (e) {
      Get.snackbar('Error', 'Sign-in failed: $e', duration: const Duration(seconds: 5));
      developer.log('Sign-in failed: $e', name: 'AuthService');
    }
  }

  Future<void> _storeFcmToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        developer.log('Failed to retrieve FCM token', name: 'AuthService');
        return;
      }
      await _firestore.collection('users').doc(uid).set(
        {
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      developer.log('FCM token stored for uid=$uid: $token', name: 'AuthService');
    } catch (e) {
      developer.log('Error storing FCM token: $e', name: 'AuthService');
      Get.snackbar('Error', 'Failed to store FCM token: $e', duration: const Duration(seconds: 5));
    }
  }

  Future<void> updateFcmToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        developer.log('Failed to retrieve FCM token for update', name: 'AuthService');
        return;
      }
      await _firestore.collection('users').doc(uid).set(
        {
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      developer.log('FCM token updated for uid=$uid: $token', name: 'AuthService');
    } catch (e) {
      developer.log('Error updating FCM token: $e', name: 'AuthService');
      Get.snackbar('Error', 'Failed to update FCM token: $e', duration: const Duration(seconds: 5));
    }
  }

  void listenForTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set(
          {
            'fcmToken': newToken,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        developer.log('FCM token refreshed and updated for uid=${user.uid}: $newToken', name: 'AuthService');
      } else {
        developer.log('No user logged in during token refresh', name: 'AuthService');
      }
    }).onError((e) {
      developer.log('Error in FCM token refresh listener: $e', name: 'AuthService');
    });
  }
}