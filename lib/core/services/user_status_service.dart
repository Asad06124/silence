import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

class UserStatusService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  _AppLifecycleObserver? _lifecycleObserver;
  String? _currentUid;

  @override
  void onInit() {
    super.onInit();
    _setupAuthListener();

    final user = _auth.currentUser;
    if (user != null) {
      _currentUid = user.uid;
      attachLifecycleObserver(user.uid);
      setOnline(user.uid, true);
    }

    developer.log('✅ UserStatusService initialized', name: 'UserStatusService');
  }



void _setupAuthListener() {
  _auth.authStateChanges().listen((User? user) async {
    final previousUid = _currentUid;

    if (user == null) {
      if (previousUid != null) {
        await setOnline(previousUid, false);
        developer.log('🔴 Previous user $previousUid set offline (logout)', name: 'UserStatusService');
      }
      _currentUid = null;
      detachLifecycleObserver();
    } else {
      if (previousUid != null && previousUid != user.uid) {
        await setOnline(previousUid, false);
        developer.log('🔄 Previous user $previousUid set offline (switch)', name: 'UserStatusService');
      }

      _currentUid = user.uid;
      await setOnline(user.uid, true);
      detachLifecycleObserver(); // 🔁 detach old observer
      attachLifecycleObserver(user.uid); // ✅ attach new observer
      developer.log('🟢 New user ${user.uid} set online and observer attached', name: 'UserStatusService');
    }
  });
}


  void attachLifecycleObserver(String uid) {
    detachLifecycleObserver();
    _lifecycleObserver = _AppLifecycleObserver(this, uid);
    WidgetsBinding.instance.addObserver(_lifecycleObserver!);
    developer.log('🔗 Lifecycle observer attached for $uid', name: 'UserStatusService');
  }

  void detachLifecycleObserver() {
    if (_lifecycleObserver != null) {
      WidgetsBinding.instance.removeObserver(_lifecycleObserver!);
      developer.log('🔕 Lifecycle observer detached', name: 'UserStatusService');
      _lifecycleObserver = null;
    }
  }

Future<void> setOnline(String uid, bool isOnline) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null || currentUser.uid != uid) {
    developer.log('⛔ Skipping setOnline: no valid user or mismatched uid', name: 'UserStatusService');
    return;
  }

  try {
    final docRef = _firestore.collection('users').doc(uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      developer.log('⚠️ User document not found for $uid', name: 'UserStatusService');
      return;
    }

    await docRef.set({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    developer.log('✅ Status set uid=$uid online=$isOnline', name: 'UserStatusService');
  } catch (e) {
    developer.log('❌ Error setting status: $e', stackTrace: StackTrace.current, name: 'UserStatusService');
    if (e.toString().contains('permission-denied')) {
      Get.snackbar('Permission Error', 'You do not have access to update user status.');
    }
  }
}


  Future<void> updateStatusOnAppStateChange(String uid, AppLifecycleState state) async {
    if (uid.isEmpty) return;

    try {
      switch (state) {
        case AppLifecycleState.resumed:
          await setOnline(uid, true);
          break;
        case AppLifecycleState.inactive:
        case AppLifecycleState.paused:
        case AppLifecycleState.detached:
        case AppLifecycleState.hidden:
          await setOnline(uid, false);
          break;
        default:
          await setOnline(uid, false);
      }
    } catch (e) {
      developer.log('❌ Failed to update status on app state change: $e', name: 'UserStatusService');
    }
  }

  @override
  void onClose() {
    detachLifecycleObserver();
    super.onClose();
  }
}

class _AppLifecycleObserver extends WidgetsBindingObserver {
  final UserStatusService _service;
  final String uid;

  _AppLifecycleObserver(this._service, this.uid);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid != uid) return;
    _service.updateStatusOnAppStateChange(uid, state);
  }
}
