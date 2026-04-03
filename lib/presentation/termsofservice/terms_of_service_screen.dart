import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
  double lineOffset = 0; // offset for moving line

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent, // transparent for better control
        statusBarIconBrightness: Brightness.dark, // dark icons
        statusBarBrightness: Brightness.light, // for iOS
      ),
      child: Scaffold(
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
            "Term of Services",
            style: TextStyle(
              fontFamily: "DM Sans",
              fontWeight: FontWeight.w600, // SemiBold
              fontSize: 18.sp,
              color: Colors.black,
            ),
          ),
          centerTitle: true,

          /// 🔥 Force dark icons on white status bar
          systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.white, // background same as AppBar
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeading("Introduction"),
                      _buildText(
                        "We are committed to protecting your privacy. this privacy policy explains how we collect, use, disclose, safeguard your information when you visit our website use our services, or engage with us in other ways. please read this policy carefully",
                      ),
                      SizedBox(height: 20.h),

                      _buildHeading("Use Of Our Services"),
                      _buildText(
                        "License: We Grant You A Limited, Non–Exclusive, Non–Transferable License To Access And Use Our Website For Personal, Non–Commercial Purposes In Accordance With These Terms.\n"
                        "Prohibited Activities: You Agree Not To Engage In Any Unlawful, Harmful, Or Disruptive Activities, Including But Not Limited To:\n"
                        "• Hacking, Spamming, Or Transmitting Malware.\n"
                        "• Using The Website To Infringe On Any Intellectual Property Rights.\n"
                        "• Engaging In Fraudulent Activities",
                      ),
                      SizedBox(height: 20.h),

                      _buildHeading("Account"),
                      _buildText(
                        "To Use Certain Services, You May Need To Create An Account. You Are Responsible For Maintaining The Confidentiality Of Your Account Credentials And For All Activities That Occur Under Your Account.",
                      ),
                      SizedBox(height: 20.h),

                      _buildHeading("Payment And Billing"),
                      _buildText(
                        "If You Make A Purchase Through Our Website, You Agree To Provide Accurate Payment Information. We Reserve The Right To Refuse Or Cancel Any Orders For Reasons Such As Product Availability, Errors In Pricing, Or Fraud Detection",
                      ),
                      SizedBox(height: 20.h),

                      _buildHeading("Use Of Our Services"),
                      _buildText(
                        "License: We Grant You A Limited, Non–Exclusive, Non–Transferable License To Access And Use Our Website For Personal, Non–Commercial Purposes In Accordance With These Terms.\n"
                        "Prohibited Activities: You Agree Not To Engage In Any Unlawful, Harmful, Or Disruptive Activities, Including But Not Limited To:\n"
                        "• Hacking, Spamming, Or Transmitting Malware.\n"
                        "• Using The Website To Infringe On Any Intellectual Property Rights.\n"
                        "• Engaging In Fraudulent Activities",
                      ),
                      SizedBox(height: 600.h), // just extra space for scrolling
                    ],
                  ),
                ),

                // 👉 Moving vertical line (with padding from right)
                Positioned(
                  right: 10, // padding from right edge
                  top: 20.h + lineOffset,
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
