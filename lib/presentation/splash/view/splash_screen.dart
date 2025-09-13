import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/splash/widgets/circular_indicator_widget.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Logo positioned slightly down
              Padding(
                padding: EdgeInsets.only(top: 50.h), // Adjust to move logo down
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
                  padding: EdgeInsets.only(
                    top: 600.h,
                  ), // Position as per your design
                  child: DottedCircularIndicator(
                    color: AppColors.textPrimary,
                    size: 60.w, // Adjust size as needed
                    dotRadius: 3.0, // Adjust dot size
                    dotCount: 12, // Number of dots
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
