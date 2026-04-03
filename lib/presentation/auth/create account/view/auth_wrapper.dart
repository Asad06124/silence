import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:silence/core/routes/app_routes.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 🟡 Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 🟢 Logged in
        if (snapshot.hasData && snapshot.data != null) {
          Future.microtask(() => Get.offAllNamed(AppRoutes.home)); // Replace with your home route
          return const SizedBox.shrink();
        }

        // 🔴 Not logged in
        Future.microtask(() => Get.offAllNamed(AppRoutes.login));
        return const SizedBox.shrink();
      },
    );
  }
}
