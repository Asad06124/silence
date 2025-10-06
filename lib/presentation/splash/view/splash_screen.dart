import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/splash/widgets/circular_indicator_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateBasedOnAuthState();
  }

  Future<void> _navigateBasedOnAuthState() async {
    await Future.delayed(const Duration(seconds: 2)); // splash delay

    // 🕑 Wait briefly for Firebase to restore user state
    await Future.delayed(const Duration(milliseconds: 500));

    final FirebaseAuth auth = FirebaseAuth.instance;
    final User? user = auth.currentUser;

    if (user != null) {
      bool isProfileCompleted = false;

      try {
        final prefs = await SharedPreferences.getInstance();
        isProfileCompleted = prefs.getBool('isProfileCompleted_${user.uid}') ?? false;
      } catch (_) {
        // fallback to Firestore if SharedPref fails
        final docSnapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (docSnapshot.exists) {
          isProfileCompleted = docSnapshot.data()?['isProfileCompleted'] ?? false;
        }
      }

      if (isProfileCompleted) {
        // ✅ Profile completed → Go to BottomNav
        Get.offAllNamed('/navigationbar');
      } else {
        // ⚠️ Not completed → Go to Complete Profile screen
        Get.offAllNamed('/createAccount');
      }
    } else {
      // 🔴 No user → Go to Login
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 50.h),
                child: Center(
                  child: Image.asset(
                    'assets/images/splash.png',
                    width: 170.w,
                    height: 170.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 600.h),
                  child: DottedCircularIndicator(
                    color: AppColors.textPrimary,
                    size: 60.w,
                    dotRadius: 3.0,
                    dotCount: 12,
                  ),
                ),
              ),

              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 40.h),
                  child: BodyText(
                    'Version 1.0.1',
                    align: TextAlign.center,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
