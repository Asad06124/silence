import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  double lineOffset = 0; // how much to move line

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Privacy Policy",
          style: TextStyle(
            fontFamily: "DM Sans",
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
            color: Colors.black,
          ),
        ),
        centerTitle: true,

        /// 🔥 Force dark icons on white status bar
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.white, // same as AppBar bg
          statusBarIconBrightness: Brightness.dark, // dark icons for Android
          statusBarBrightness: Brightness.light, // dark icons for iOS
        ),
      ),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: (scroll) {
            setState(() {
              lineOffset = scroll.metrics.pixels;
            });
            return true;
          },
          child: Stack(
            children: [
              // 👉 Scrollable content
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeading("Introduction"),
                    _buildText(
                      "We are committed to protecting your privacy. this privacy policy explains how we collect, use, disclose, safeguard your information when you visit our website use our services, or engage with us in other ways. please read this policy carefully",
                    ),
                    SizedBox(height: 20.h),

                    _buildHeading("How We Use Your Information?"),
                    _buildText(
                      "We Use Your Personal Information For The Following Purposes:\n"
                      "1. To Provide And Improve Our Services.\n"
                      "2. To Process Payments And Fulfill Orders.\n"
                      "3. To Communicate With You, Including Sending Service–Related Updates, Marketing Communications (If You Have Consented), And Customer Support.",
                    ),
                    SizedBox(height: 20.h),

                    _buildHeading("Security"),
                    _buildText(
                      "We Implement Reasonable Measures To Protect Your Personal Information. However, No Method Of Transmission Over The Internet Is Completely Secure, And We Cannot Guarantee The Security Of Your Information.",
                    ),
                    SizedBox(height: 20.h),

                    _buildHeading("Information We Collect"),
                    _buildText(
                      "We Collect The Following Types Of Information:\n"
                      "1. Personal Information: When You Register For An Account, Place An Order, Or Communicate With Us, We May Collect Personal Information Such As Your Name, Email Address, Phone Number, Mailing Address, And Payment Details.\n"
                      "2. Usage Data: We Collect Data On How You Access And Use Our Website, Including Your IP Address, Browser Type, Device Type, And Activity On Our Site.\n"
                      "3. Cookies And Tracking Technologies: We Use Cookies And Similar Technologies To Enhance Your Experience, Analyze Usage, And Improve Our Services.",
                    ),
                    SizedBox(height: 600.h), // extra space for scroll
                  ],
                ),
              ),

              // 👉 Moving vertical line
              Positioned(
                right: 10,
                top: 20.h + lineOffset, // moves down with scroll
                child: Container(
                  width: 3.w,
                  height: 120.h,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Heading Text
  Widget _buildHeading(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: "DM Sans",
        fontWeight: FontWeight.w600,
        fontSize: 20.sp,
        height: 1.0,
        color: Colors.black,
      ),
    );
  }

  /// Body / Sub Text
  Widget _buildText(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: "DM Sans",
          fontWeight: FontWeight.w500,
          fontSize: 12.sp,
          height: 1.3,
          color: const Color(0xFF464646),
        ),
      ),
    );
  }
}
