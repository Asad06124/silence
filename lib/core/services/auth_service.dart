import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Logger logger = Logger();

  String? _verificationId;
  int? _resendToken;
  Completer<void>? _verificationCompleter;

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
            logger.i('AuthService: FCM token refreshed for uid=${user.uid}');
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
    _verificationCompleter = Completer<void>();
    try {
      await _configurePhoneAuthForCurrentPlatform();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          logger.i('AuthService: Verification completed automatically');
          await _signInWithCredential(credential);
          _completeVerification();
        },
        verificationFailed: (FirebaseAuthException e) {
          logger.e(
            'AuthService: Resend verification failed - ${e.code}: ${e.message}',
            error: e,
            stackTrace: StackTrace.current,
          );
          _completeVerification(error: e);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          logger.i('AuthService: OTP resent, verificationId=$verificationId');
          _completeVerification();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          logger.i(
            'AuthService: Auto retrieval timeout, verificationId=$verificationId',
          );
          _completeVerification();
        },
        timeout: const Duration(seconds: 60),
      );
      await _verificationCompleter!.future;
    } catch (e, s) {
      logger.e('AuthService: Error resending OTP', error: e, stackTrace: s);
      rethrow;
    } finally {
      _verificationCompleter = null;
    }
  }

  Future<void> sendOtp(String phoneNumber) async {
    logger.i('AuthService: Sending OTP for $phoneNumber');
    _verificationCompleter = Completer<void>();
    try {
      await _configurePhoneAuthForCurrentPlatform();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          logger.i('AuthService: Verification completed automatically');
          await _signInWithCredential(credential);
          _completeVerification();
        },
        verificationFailed: (FirebaseAuthException e) {
          logger.e(
            'AuthService: Verification failed - ${e.code}: ${e.message}',
            error: e,
            stackTrace: StackTrace.current,
          );
          _completeVerification(error: e);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          logger.i(
            'AuthService: Code sent, verificationId=$verificationId, resendToken=$resendToken',
          );
          _completeVerification();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
          logger.i(
            'AuthService: Auto retrieval timeout, verificationId=$verificationId',
          );
          _completeVerification();
        },
        timeout: const Duration(seconds: 60),
      );
      await _verificationCompleter!.future;
    } catch (e, s) {
      logger.e('AuthService: Error sending OTP', error: e, stackTrace: s);
      rethrow;
    } finally {
      _verificationCompleter = null;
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
      logger.i('AuthService: FCM token updated for uid=$uid');
    } catch (e, s) {
      logger.e(
        'AuthService: Error updating FCM token',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<UserCredential> verifyOtp(String otp) async {
    if (_verificationId == null) {
      logger.e('AuthService: No verification ID found');
      throw FirebaseAuthException(
        code: 'missing-verification-id',
        message: 'No verification ID found. Please request a new code.',
      );
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: otp,
    );
    return _signInWithCredential(credential);
  }

  void _completeVerification({Object? error}) {
    if (_verificationCompleter == null || _verificationCompleter!.isCompleted) {
      return;
    }
    if (error != null) {
      _verificationCompleter!.completeError(error);
    } else {
      _verificationCompleter!.complete();
    }
  }

  Future<void> _configurePhoneAuthForCurrentPlatform() async {
    if (!kReleaseMode) {
      await _auth.setSettings(appVerificationDisabledForTesting: true);
      logger.i('AuthService: Debug phone auth testing mode enabled');
    }
  }

  Future<UserCredential> _signInWithCredential(
    PhoneAuthCredential credential,
  ) async {
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user != null) {
      await _storeFcmToken(user.uid);
      logger.i('AuthService: Sign-in successful, uid=${user.uid}');
    }
    return userCredential;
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
        'isProfileCompleted': false,
      }, SetOptions(merge: true));
      logger.i('AuthService: FCM token stored for uid=$uid');
    } catch (e, s) {
      logger.e('AuthService: Error storing FCM token', error: e, stackTrace: s);
    }
  }
}
