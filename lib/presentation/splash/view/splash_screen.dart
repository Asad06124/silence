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
    // Navigate after 2 seconds
    Timer(const Duration(seconds: 2), () {
      Get.offNamed('/language'); 
      // 👆 This removes splash from stack and goes to onboarding1
    });
  }

  @override
  Widget build(BuildContext context) 
  {
    Future.delayed(const Duration(seconds: 2), () async {
      final user = FirebaseAuth.instance.currentUser;
      //developer.log('SplashScreen: Current user: ${user?.uid}', name: 'SplashScreen');
      
      if (user != null) {
        bool isProfileCompleted = false;
        try {
          final prefs = await SharedPreferences.getInstance();
          isProfileCompleted = prefs.getBool('isProfileCompleted_${user.uid}') ?? false;
          //developer.log('SplashScreen: isProfileCompleted from shared_preferences: $isProfileCompleted', name: 'SplashScreen');
        } catch (e) {
          //developer.log('SplashScreen: Error reading shared_preferences: $e', name: 'SplashScreen');
          // Fallback to Firestore
          final docSnapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
          if (docSnapshot.exists) {
            isProfileCompleted = docSnapshot.data()?['isProfileCompleted'] ?? false;
           // developer.log('SplashScreen: isProfileCompleted from Firestore: $isProfileCompleted', name: 'SplashScreen');
          }
        }
        
        if (isProfileCompleted) {
          Get.offAllNamed('/navigationbar');
        } else {
          Get.offAllNamed('/createAccount');
        }
      } else {
        Get.offAllNamed('/login');
      }
    });
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Logo positioned slightly down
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
              // Circular Progress Indicator with dotted effect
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
              // Version text at the bottom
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
