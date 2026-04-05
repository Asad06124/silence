import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/routes/app_routes.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Logger logger = Logger();

  String? _verificationId;
  int? _resendToken;

  int? get resendToken => _resendToken;
  String? get verificationId => _verificationId;

  void listenForTokenRefresh() {
    _messaging.onTokenRefresh
        .listen((newToken) async {
          final user = _auth.currentUser;
          if (user != null) {
            await _firestore.collection('users').doc(user.uid).set({
              'fcmToken': newToken,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
            logger.i(
              'AuthService: FCM token refreshed and updated for uid=${user.uid}: $newToken',
            );
          } else {
            logger.w('AuthService: No user logged in during token refresh');
          }
        })
        .onError((e, s) {
          logger.e(
            'AuthService: Error in FCM token refresh listener',
            error: e,
            stackTrace: s,
          );
        });
  }

  Future<void> resendOtp(String phoneNumber) async {
    logger.i('AuthService: Resending OTP for $phoneNumber');
    try {
      await _configurePhoneAuthForCurrentPlatform();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          logger.i('AuthService: Verification completed automatically');
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          logger.e(
            'AuthService: Resend verification failed - ${e.code}: ${e.message}',
            error: e,
            stackTrace: StackTrace.current,
          );
          Get.snackbar(
            'Error',
            e.message ?? 'Verification failed',
            duration: const Duration(seconds: 5),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          logger.i('AuthService: OTP resent, verificationId=$verificationId');
          Get.toNamed(
            AppRoutes.otp,
            arguments: {'verificationId': verificationId},
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          logger.i(
            'AuthService: Auto retrieval timeout, verificationId=$verificationId',
          );
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e, s) {
      logger.e('AuthService: Error resending OTP', error: e, stackTrace: s);
      Get.snackbar(
        'Error',
        'Failed to resend OTP: $e',
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> sendOtp(String phoneNumber) async {
    logger.i('AuthService: Sending OTP for $phoneNumber');
    try {
      await _configurePhoneAuthForCurrentPlatform();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          logger.i('AuthService: Verification completed automatically');
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          logger.e(
            'AuthService: Verification failed - ${e.code}: ${e.message}',
            error: e,
            stackTrace: StackTrace.current,
          );
          Get.snackbar(
            'Error',
            e.message ?? 'Verification failed',
            duration: const Duration(seconds: 5),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          logger.i(
            'AuthService: Code sent, verificationId=$verificationId, resendToken=$resendToken',
          );
          Get.toNamed(
            AppRoutes.otp,
            arguments: {'verificationId': verificationId},
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          logger.i(
            'AuthService: Auto retrieval timeout, verificationId=$verificationId',
          );
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e, s) {
      logger.e('AuthService: Error sending OTP', error: e, stackTrace: s);
      Get.snackbar(
        'Error',
        'Failed to send OTP: $e',
        duration: const Duration(seconds: 5),
      );
      rethrow;
    }
  }

  Future<void> updateFcmToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        logger.w('AuthService: Failed to retrieve FCM token for update');
        return;
      }
      await _firestore.collection('users').doc(uid).set({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      logger.i('AuthService: FCM token updated for uid=$uid: $token');
    } catch (e, s) {
      logger.e(
        'AuthService: Error updating FCM token',
        error: e,
        stackTrace: s,
      );
      Get.snackbar(
        'Error',
        'Failed to update FCM token: $e',
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> verifyOtp(String otp) async {
    if (_verificationId == null) {
      logger.e('AuthService: No verification ID found');
      Get.snackbar(
        'Error',
        'No verification ID found',
        duration: const Duration(seconds: 5),
      );
      return;
    }
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      await _signInWithCredential(credential);
    } catch (e, s) {
      logger.e('AuthService: Invalid OTP', error: e, stackTrace: s);
      Get.snackbar(
        'Error',
        'Invalid OTP: $e',
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> _configurePhoneAuthForCurrentPlatform() async {
    // iOS debug builds can crash in native phone auth app verification flow
    // when simulator/device test config is incomplete. This keeps dev flow safe.
    if (!kReleaseMode && defaultTargetPlatform == TargetPlatform.iOS) {
      await _auth.setSettings(appVerificationDisabledForTesting: true);
      logger.i('AuthService: iOS debug phone auth testing mode enabled');
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        await _storeFcmToken(userCredential.user!.uid);
        logger.i(
          'AuthService: Sign-in successful, uid=${userCredential.user!.uid}',
        );
        Get.offAllNamed(AppRoutes.createAccount);
      }
    } catch (e, s) {
      logger.e('AuthService: Sign-in failed', error: e, stackTrace: s);
      Get.snackbar(
        'Error',
        'Sign-in failed: $e',
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> _storeFcmToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        logger.w('AuthService: Failed to retrieve FCM token');
        return;
      }
      await _firestore.collection('users').doc(uid).set({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
        'isProfileCompleted': false, // Initialize for new users
      }, SetOptions(merge: true));
      logger.i('AuthService: FCM token stored for uid=$uid: $token');
    } catch (e, s) {
      logger.e('AuthService: Error storing FCM token', error: e, stackTrace: s);
      Get.snackbar(
        'Error',
        'Failed to store FCM token: $e',
        duration: const Duration(seconds: 5),
      );
    }
  }
}
