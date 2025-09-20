import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_text_styles.dart';
import 'package:silence/core/theme/app_typography.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  int _selectedIndex = -1; // Track selected language index

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        elevation: 0,

        // ✅ Fix status bar icons
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // Android → black icons
          statusBarBrightness: Brightness.light,   // iOS → dark text
        ),

        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/arrow.svg',
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn),
          ),
          onPressed: () => Get.back(),
        ),
        title: HeadingDm20('Language', align: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Get.toNamed('/onboarding1'),
            child: Text(
              'Done',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.normal,
                fontSize: 16.sp,
                height: 1.2,
                letterSpacing: 0,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: 20.w),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ListView(
                    children: [
                      SizedBox(height: 20.h),
                      _buildLanguageItem(
                        0,
                        'United States (US)',
                        '(English)',
                        'assets/icons/us_flag.svg',
                      ),
                      _buildLanguageItem(
                        1,
                        'Egypt (EG)',
                        '(العربية)',
                        'assets/icons/egypt_flag.svg',
                      ),
                      _buildLanguageItem(
                        2,
                        'Germany (DE)',
                        '(Deutsch)',
                        'assets/icons/germany_flag.svg',
                      ),
                      _buildLanguageItem(
                        3,
                        'Italy (IT)',
                        '(Italiano)',
                        'assets/icons/italy_flag.svg',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguageItem(
    int index,
    String country,
    String language,
    String flagAsset,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 10.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedIndex == index
                ? AppColors.primary
                : AppColors.textSecondary.withOpacity(0.5),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            SvgPicture.asset(flagAsset, width: 24.w, height: 24.h),
            SizedBox(width: 8.w),
            SubHeadingDm16(country, align: TextAlign.start),
            const Spacer(),
            SubHeadingDm16(
              language,
              align: TextAlign.center,
              color: const Color(0xFF666666),
            ),
          ],
        ),
      ),
    );
  }
}
