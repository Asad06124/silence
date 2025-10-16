import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

class UserStatusService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    _setupAuthListener();
    _setupAppLifecycleListener();
    developer.log('UserStatusService initialized', name: 'UserStatusService');
  }

  // ---------- AUTH ----------
  void _setupAuthListener() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        await setOnline(user.uid, true);
        _setupOnDisconnect(user.uid);
      } else {
        developer.log('User signed out', name: 'UserStatusService');
      }
    });
  }

  // ---------- LIFECYCLE ----------
  void _setupAppLifecycleListener() {
    WidgetsBinding.instance.addObserver(_AppLifecycleObserver(this));
  }

  // ---------- WRITE ----------
  Future<void> setOnline(String uid, bool isOnline) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        {
          'isOnline': isOnline,
          'lastSeen': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      developer.log('Status set uid=$uid online=$isOnline', name: 'UserStatusService');
    } catch (e) {
      developer.log('Error setting status: $e', stackTrace: StackTrace.current, name: 'UserStatusService');
    }
  }

  // ---------- DISCONNECT ----------
  void _setupOnDisconnect(String uid) {
    final ref = _firestore.collection('users').doc(uid);
    ref.set({
      'isOnline': false,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).catchError((e) {
      developer.log('onDisconnect error: $e', stackTrace: StackTrace.current, name: 'UserStatusService');
    });
  }

  // ---------- APP STATE ----------
  Future<void> updateStatusOnAppStateChange(String uid, AppLifecycleState state) async {
    if (uid.isEmpty) return;
    if (state == AppLifecycleState.resumed) {
      await setOnline(uid, true);
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      await setOnline(uid, false);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(_AppLifecycleObserver(this));
    super.onClose();
  }
}

class _AppLifecycleObserver extends WidgetsBindingObserver {
  final UserStatusService _service;

  _AppLifecycleObserver(this._service);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _service.updateStatusOnAppStateChange(user.uid, state);
    }
  }
}