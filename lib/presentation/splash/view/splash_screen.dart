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
    _navigateFromSplash();
  }

Future<void> _navigateFromSplash() async {
  try {
    // Give splash logo time to show
    await Future.delayed(const Duration(seconds: 1));

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    final hasSelectedLanguage = prefs.getBool('hasSelectedLanguage') ?? false;
    final user = FirebaseAuth.instance.currentUser;

    // 🟢 STEP 1: If user has not selected a language yet
    if (!hasSelectedLanguage) {
      Get.offAllNamed(
        '/language',
        arguments: {'fromSplash': true}, // 👈 pass flag here
      );
      return;
    }

    // 🟢 STEP 2: If user has not completed onboarding yet
    if (!hasSeenOnboarding) {
      Get.offAllNamed('/onboarding1');
      return;
    }

    // 🟢 STEP 3: If no user logged in, go to login
    if (user == null) {
      Get.offAllNamed('/login');
      return;
    }

    // 🟢 STEP 4: If logged in, check if profile completed
    bool isProfileCompleted =
        prefs.getBool('isProfileCompleted_${user.uid}') ?? false;

    if (!isProfileCompleted) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      isProfileCompleted = doc.data()?['isProfileCompleted'] ?? false;
    }

    if (isProfileCompleted) {
      Get.offAllNamed('/navigationbar');
    } else {
      Get.offAllNamed('/createAccount');
    }
  } catch (e) {
    // fallback to login in case something unexpected happens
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
                    'Version 1.3.9',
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